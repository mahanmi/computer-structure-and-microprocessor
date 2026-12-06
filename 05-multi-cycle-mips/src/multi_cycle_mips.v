
`timescale 1ns / 100ps

`define ADD 3'b000
`define SUB 3'b001
`define SLT 3'b010
`define SLTU 3'b011
`define AND 3'b100
`define XOR 3'b101
`define OR 3'b110
`define NOR 3'b111

`default_nettype none

module multi_cycle_mips (

    input wire clk,
    input wire reset,

    // Memory Ports
    output wire [31:0] mem_addr,
    input  wire [31:0] mem_read_data,
    output wire [31:0] mem_write_data,
    output wire        mem_read,
    output wire        mem_write
);

  // Data Path Registers
  reg MRE, MWE;
  reg [31:0] A, B, PC, IR, MDR, MAR;

  // Data Path Control Lines, don't forget, regs are not always register !!
  reg setMRE, clrMRE, setMWE, clrMWE;
  reg Awrt, Bwrt, RFwrt, PCwrt, IRwrt, MDRwrt, MARwrt;

  // Memory Ports Bindings
  assign mem_addr = MAR;
  assign mem_read = MRE;
  assign mem_write = MWE;
  assign mem_write_data = B;

  // Mux & ALU Control Line
  reg [2:0] aluOp;
  reg [1:0] aluSelB;
  reg [1:0] PCSrc;
  reg [1:0] RegDst;
  reg [2:0] MemtoReg;
  reg SgnExt, aluSelA, IorD;

  // Wiring
  wire aluZero;

  wire [31:0] aluResult, RD1, RD2;

  wire [ 4:0] RR1 = IR[25:21];
  wire [ 4:0] RR2 = IR[20:16];

  reg  [31:0] WD;
  reg  [ 4:0] WR;

  // Clocked Registers
  always @(posedge clk) begin
    if (reset) PC <= #0.1 32'h00000000;
    else if (PCwrt)
      case (PCSrc)
        2'b00:   PC <= #0.1 A;  // Reg A
        2'b01:   PC <= #0.1{PC[31:28], IR[25:0], 2'b00};  // Branch target
        2'b10:   PC <= #0.1 aluResult;  // ALU result
        default: PC <= #0.1 32'hxxxxxxxx;
      endcase

    if (Awrt) A <= #0.1 RD1;
    if (Bwrt) B <= #0.1 RD2;

    if (MARwrt) MAR <= #0.1 IorD ? aluResult : PC;

    if (IRwrt) IR <= #0.1 mem_read_data;
    if (MDRwrt) MDR <= #0.1 mem_read_data;

    if (reset | clrMRE) MRE <= #0.1 1'b0;
    else if (setMRE) MRE <= #0.1 1'b1;

    if (reset | clrMWE) MWE <= #0.1 1'b0;
    else if (setMWE) MWE <= #0.1 1'b1;
  end

  // Register File
  reg_file rf (
      .write(RFwrt),
      .*
  );

  // Sign/Zero Extension
  wire [31:0] SZout = SgnExt ? {{16{IR[15]}}, IR[15:0]} : {16'h0000, IR[15:0]};

  // ALU-A Mux
  wire [31:0] aluA = aluSelA ? A : PC;

  // ALU-B Mux
  reg  [31:0] aluB;
  always @(*)
    case (aluSelB)
      2'b00:   aluB = B;
      2'b01:   aluB = 32'h4;
      2'b10:   aluB = SZout;
      2'b11:   aluB = SZout << 2;
      default: aluB = 32'hxxxxxxxx;
    endcase

  wire [31:0] lui_out = {IR[15:0], 16'h0000};  // LUI instruction
  reg [31:0] low, high;
  wire [63:0] product;
  reg start_mul;
  wire ready_mul;

  multiplier mul_inst (
      .clk(clk),
      .start(start_mul),
      .A(A),
      .B(B),
      .Product(product),
      .ready(ready_mul)
  );

  // WR and WD Muxes
  always @(*) begin
    case (RegDst)
      2'b00:   WR = IR[20:16];  // rt
      2'b01:   WR = IR[15:11];  // rd
      2'b10:   WR = 5'b11111;  // $ra
      default: WR = 5'bxxxxx;
    endcase

    case (MemtoReg)
      3'b000:  WD = aluResult;  // ALU result
      3'b001:  WD = MDR;  // Memory data
      3'b010:  WD = PC;  // Program Counter
      3'b011:  WD = lui_out;  // LUI instruction
      3'b100:  WD = low;  // MFLO
      3'b101:  WD = high;  // MFHI
      default: WD = 32'hxxxxxxxx;  // Undefined
    endcase
  end

  my_alu alu (
      .A (aluA),
      .B (aluB),
      .Op(aluOp),
      .X (aluResult),
      .Z (aluZero)
  );


  // Controller Starts Here

  // Controller State Registers
  reg [4:0] state, nxt_state;

  // State Names & Numbers
  localparam
      RESET = 0, FETCH1 = 1, FETCH2 = 2, FETCH3 = 3, DECODE = 4,
      EX_ALU_R = 7, EX_ALU_I = 8,
      EX_MUL_1 = 9, EX_MUL_2 = 10,
      EX_LW_1 = 11, EX_LW_2 = 12, EX_LW_3 = 13, EX_LW_4 = 14, EX_LW_5 = 15,
      EX_SW_1 = 21, EX_SW_2 = 22, EX_SW_3 = 23,
      EX_BRA_1 = 25, EX_BRA_2 = 26,
      EX_MF = 27, 
      EX_JR_1 = 28, EX_JR_2 = 29,
      EX_LUI = 30,
      EX_J_1 = 31;

  // State Clocked Register 
  always @(posedge clk)
    if (reset) state <= #0.1 RESET;
    else state <= #0.1 nxt_state;

  task PrepareFetch;
    begin
      IorD = 0;
      setMRE = 1;
      MARwrt = 1;
      nxt_state = FETCH1;
    end
  endtask

  // State Machine Body Starts Here
  always @(*) begin

    nxt_state = 'bx;

    PCSrc = 2'b10;  // Default PC source is ALU result
    SgnExt = 'bx;
    IorD = 'bx;
    MemtoReg = 'bx;
    RegDst = 'bx;
    aluSelA = 'bx;
    aluSelB = 'bx;
    aluOp = 'bx;

    PCwrt = 0;
    Awrt = 0;
    Bwrt = 0;
    RFwrt = 0;
    IRwrt = 0;
    MDRwrt = 0;
    MARwrt = 0;
    setMRE = 0;
    clrMRE = 0;
    setMWE = 0;
    clrMWE = 0;

    case (state)

      RESET: PrepareFetch;

      FETCH1: nxt_state = FETCH2;

      FETCH2: nxt_state = FETCH3;

      FETCH3: begin
        PCSrc = 2'b10;
        IRwrt = 1;
        PCwrt = 1;
        clrMRE = 1;
        aluSelA = 0;
        aluSelB = 2'b01;
        aluOp = `ADD;
        nxt_state = DECODE;
      end

      DECODE: begin
        Awrt = 1;
        Bwrt = 1;
        case (IR[31:26])
          6'b000_000:  // R-format
          case (IR[5:3])
            3'b000: ;
            3'b001: nxt_state = EX_JR_1;  // jr or jalr
            3'b010: nxt_state = EX_MF;  // mfhi or mflo
            3'b011: nxt_state = EX_MUL_1;  // mul or multu
            3'b100: nxt_state = EX_ALU_R;
            3'b101: nxt_state = EX_ALU_R;
            3'b110: ;
            3'b111: ;
          endcase

          6'b001_000,  // addi
          6'b001_001,  // addiu
          6'b001_010,  // slti
          6'b001_011,  // sltiu
          6'b001_100,  // andi
          6'b001_101,  // ori
          6'b001_110:  // xori
          nxt_state = EX_ALU_I;

          6'b100_011:  // lw
          nxt_state = EX_LW_1;

          6'b101_011:  // sw
          nxt_state = EX_SW_1;

          6'b000_100,  // beq
          6'b000_101:  // bne
          nxt_state = EX_BRA_1;

          6'b001_111: nxt_state = EX_LUI;

          6'b000_010, 6'b000_011: nxt_state = EX_J_1;

        endcase
      end

      EX_ALU_R: begin
        case (IR[5:0])  // R-format funct field
          6'b100_000: begin  // add
            aluOp = `ADD;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b100_001: begin  // addu
            aluOp = `ADD;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b100_010: begin  // sub
            aluOp = `SUB;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b100_011: begin  // subu
            aluOp = `SUB;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b101_010: begin  // slt
            aluOp = `SLT;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b101_011: begin  // sltu
            aluOp = `SLTU;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end
          6'b100_100: begin  // and
            aluOp = `AND;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b100_101: begin  // or
            aluOp = `OR;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b100_110: begin  // xor
            aluOp = `XOR;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

          6'b100_111: begin  // nor
            aluOp = `NOR;
            aluSelA = 1'b1;
            aluSelB = 2'b00;
            RFwrt = 1;
            RegDst = 1;
            MemtoReg = 0;
            PrepareFetch;
          end

        endcase
      end

      EX_ALU_I: begin

        aluSelA = 1'b1;  // ALU A is A
        aluSelB = 2'b10;  // Sign/Zero extension
        MemtoReg = 0;  // Memory to register is ALU result
        RegDst = 0;  // Destination is rt
        RFwrt = 1;  // Write register file

        case (IR[31:26])
          6'b001_000: begin  // addi
            aluOp  = `ADD;
            SgnExt = 1;  // Sign extension
          end

          6'b001_001: begin  // addiu
            aluOp  = `ADD;
            SgnExt = 0;  // Zero extension
          end

          6'b001_010: begin  // slti
            aluOp  = `SLT;
            SgnExt = 1;  // Sign extension
          end

          6'b001_011: begin  // sltiu
            aluOp  = `SLTU;
            SgnExt = 0;  // Zero extension
          end

          6'b001_100: begin  // andi
            aluOp  = `AND;
            SgnExt = 0;  // Zero extension
          end

          6'b001_101: begin  // ori
            aluOp  = `OR;
            SgnExt = 0;  // Zero extension
          end

          6'b001_110: begin  // xori
            aluOp  = `XOR;
            SgnExt = 0;  // Zero extension
          end
        endcase

        PrepareFetch;

      end

      EX_LW_1: begin
        IorD = 1;  // Memory address is ALU result
        aluSelA = 1'b1;  // ALU A is A
        aluSelB = 2'b10;  // Sign/Zero extension
        SgnExt = 1;  // Sign extension
        aluOp = `ADD;
        setMRE = 1;
        MARwrt = 1;
        nxt_state = EX_LW_2;
      end

      EX_LW_2: nxt_state = EX_LW_3;

      EX_LW_3: nxt_state = EX_LW_4;

      EX_LW_4: begin
        MDRwrt = 1;  // Write memory data register
        clrMRE = 1;  // Clear memory read enable
        nxt_state = EX_LW_5;
      end

      EX_LW_5: begin
        RFwrt = 1;  // Write register file
        MemtoReg = 1;  // Memory to register
        RegDst = 0;  // Destination is rt
        PrepareFetch;
      end

      EX_SW_1: begin
        IorD = 1;  // Memory address is ALU result
        aluSelA = 1'b1;  // ALU A is A
        aluSelB = 2'b10;  // Sign/Zero extension
        SgnExt = 1;  // Sign extension
        aluOp = `ADD;
        setMWE = 1;
        MARwrt = 1;  // Write MAR
        nxt_state = EX_SW_2;
      end

      EX_SW_2: begin
        clrMWE = 1;  // Clear memory write enable
        nxt_state = EX_SW_3;
      end

      EX_SW_3: begin
        PrepareFetch;
      end

      EX_BRA_1: begin
        aluSelA = 1'b1;  // ALU A is A
        aluSelB = 2'b00;  // ALU B is B
        aluOp   = `SUB;
        case (IR[26])
          1'b1: begin  // beq
            if (aluZero != 1) nxt_state = EX_BRA_2;
            else PrepareFetch;
          end
          1'b0: begin  // bne
            if (aluZero == 1) nxt_state = EX_BRA_2;
            else PrepareFetch;
          end
        endcase
      end

      EX_BRA_2: begin
        PCSrc = 2'b10;  // PC source is ALU result
        aluSelA = 0;  // ALU A is PC
        aluSelB = 2'b11;  // ALU B is Sign/Zero extension << 2
        SgnExt = 1;  // Sign extension
        aluOp = `ADD;
        PCwrt = 1;  // Write PC
        setMRE = 1;  // Set memory read enable
        MARwrt = 1;  // Write MAR
        IorD = 1;  // Memory address is ALU result
        nxt_state = FETCH1;  // Go back to fetch state
      end

      EX_JR_1: begin
        if (IR[0]) begin  // jalr
          RegDst = 2'b10;  // Destination is $ra
          RFwrt = 1;  // Write register file
          MemtoReg = 3'b010;  // Memory to register is PC
        end
        PCSrc = 2'b00;  // PC source is A
        PCwrt = 1;  // Write PC
        nxt_state = EX_JR_2;  // Go to next state
      end

      EX_JR_2: begin
        PrepareFetch;  // Go back to fetch state
      end


      EX_MF: begin
        case (IR[5:0])  // R-format funct field
          6'b010_000: begin  // mfhi
            RFwrt = 1;
            RegDst = 2'b01;
            MemtoReg = 3'b101;
            PrepareFetch;
          end

          6'b010_010: begin  // mflo
            RFwrt = 1;
            RegDst = 2'b01;
            MemtoReg = 3'b100;
            PrepareFetch;
          end
        endcase
      end

      EX_LUI: begin
        RFwrt = 1;
        RegDst = 2'b00;
        MemtoReg = 3'b011;
        PrepareFetch;
      end

      EX_J_1: begin
        PCSrc = 2'b01;  // PC source is branch target
        PCwrt = 1;  // Write PC
        if (IR[31:26] == 6'b000011) begin  // JAL instruction
          MemtoReg = 3'b010;
          RegDst = 2'b10;
          RFwrt = 1;  // Write register file
        end
        nxt_state = EX_JR_2;
      end

      EX_MUL_1: begin
        start_mul = 1;  // Start multiplication
        aluSelA   = 1'b1;  // ALU A is A
        aluSelB   = 2'b00;  // ALU B is B
        nxt_state = EX_MUL_2;  // Go to next state
      end

      EX_MUL_2: begin
        if (ready_mul) begin
          low  = product[31:0];  // Get lower part of product
          high = product[63:32];  // Get higher part of product
          PrepareFetch;  // Go back to fetch state
        end else begin
          start_mul = 0;  // Stop multiplication
          nxt_state = EX_MUL_2;  // Stay in the same state until ready
        end
      end

    endcase

  end

endmodule

//==============================================================================

module my_alu (
    input wire [ 2:0] Op,
    input wire [31:0] A,
    input wire [31:0] B,

    output wire [31:0] X,
    output wire        Z
);

  wire sub = Op != `ADD;

  wire [31:0] bb = sub ? ~B : B;

  wire [32:0] sum = A + bb + sub;

  wire sltu = !sum[32];

  wire v = sub ? (A[31] != B[31] && A[31] != sum[31]) : (A[31] == B[31] && A[31] != sum[31]);

  wire slt = v ^ sum[31];

  reg [31:0] x;

  always @(*)
    case (Op)
      `ADD: x = sum;
      `SUB: x = sum;
      `SLT: x = slt;
      `SLTU: x = sltu;
      `AND: x = A & B;
      `OR: x = A | B;
      `NOR: x = ~(A | B);
      `XOR: x = A ^ B;
      default: x = 32'hxxxxxxxx;
    endcase

  assign #2 X = x;
  assign #2 Z = x == 32'h00000000;

endmodule

//==============================================================================

module reg_file (
    input wire clk,
    input wire write,
    input wire [4:0] WR,
    input wire [31:0] WD,
    input wire [4:0] RR1,
    input wire [4:0] RR2,
    output wire [31:0] RD1,
    output wire [31:0] RD2
);

  reg [31:0] rf_data[0:31];

  assign #2 RD1 = rf_data[RR1];
  assign #2 RD2 = rf_data[RR2];

  always @(posedge clk) begin
    if (write) rf_data[WR] <= WD;

    rf_data[0] <= 32'h00000000;
  end

endmodule

//==============================================================================

module multiplier (
    //-----------------------Port directions and deceleration
    input wire clk,
    input wire start,
    input wire [31:0] A,
    input wire [31:0] B,
    output reg [63:0] Product,
    output wire ready
);

  //------------------------------------------------------

  //----------------------------------- register deceleration
  reg [63:0] Multiplicand;
  reg [31:0] Multiplier;
  reg [5:0] counter;
  //-------------------------------------------------------

  //------------------------------------- wire deceleration
  wire product_write_enable;
  wire [63:0] adder_output;
  //---------------------------------------------------------

  //-------------------------------------- combinational logic
  assign adder_output = Multiplicand + Product;
  assign product_write_enable = Multiplier[0];
  assign ready = counter[5];
  //---------------------------------------------------------

  //--------------------------------------- sequential Logic
  always @(posedge clk)
    if (start) begin
      counter <= 6'h00;
      Multiplier <= B;
      Product <= 64'h0000000000000000;
      Multiplicand <= {32'h00000000, A};
    end else if (!ready) begin
      counter <= counter + 1;
      Multiplier <= Multiplier >> 1;
      Multiplicand <= Multiplicand << 1;

      if (product_write_enable) Product <= adder_output;
    end

endmodule
