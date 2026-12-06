//===============================================================================
//
//			Name & Student ID
//
//			Implemented Instructions are:
//			R format:  add(u), sub(u), and, or, xor, nor, slt, sltu;
//			I format:  beq, bne, lw, sw, addi(u), slti, sltiu, andi, ori, xori, lui.
//
//===============================================================================

`timescale 1ns / 1ns

`define ADD 4'h0
`define SUB 4'h1
`define SLT 4'h2
`define SLTU 4'h3
`define AND 4'h4
`define OR 4'h5
`define NOR 4'h6
`define XOR 4'h7
`define LUI 4'h8

module single_cycle_mips (
    input clk,
    input reset
);

  initial begin
    $display("Single Cycle MIPS Implemention");
    $display("Name & Student ID");
  end

  reg  [31:0] PC;  // Keep PC as it is, its name is used in higher level test bench

  wire [31:0] instr;
  wire [ 5:0] op = instr[31:26];
  wire [ 5:0] func = instr[5:0];

  wire [31:0] RD1, RD2, AluResult, MemReadData;

  wire AluZero;

  // Control Signals

  wire PCSrc;

  assign PCSrc = (op == 6'b000100 && AluZero) || (op == 6'b000101 && !AluZero);

  reg SZEn, ALUSrc, RegDst, MemtoReg, RegWrite, MemWrite;


  reg [3:0] AluOP;



  // CONTROLLER COMES HERE

  always @(*) begin
    SZEn = 1'bx;
    AluOP = 4'hx;
    ALUSrc = 1'bx;
    RegDst = 1'bx;
    MemtoReg = 1'bx;
    RegWrite = 1'b0;
    MemWrite = 1'b0;

    case (op)

      6'b000000: begin  // R-type
        case (func)
          6'b100000: begin  // add
            AluOP = `ADD;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100001: begin  // addu
            AluOP = `ADD;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100010: begin  // sub
            AluOP = `SUB;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100011: begin  // subu
            AluOP = `SUB;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b101010: begin  // slt
            AluOP = `SLT;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b101011: begin  // sltu
            AluOP = `SLTU;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100100: begin  // and
            AluOP = `AND;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100101: begin  // or
            AluOP = `OR;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100110: begin  // xor
            AluOP = `XOR;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;
          end
          6'b100111: begin  // nor
            AluOP = `NOR;
            RegDst = 1'b1;
            ALUSrc = 1'b0;
            MemtoReg = 1'b0;
            RegWrite = 1'b1;
            MemWrite = 1'b0;
            SZEn = 1'bx;

          end
        endcase
      end

      6'b001000: begin  // addi
        AluOP = `ADD;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b1;

      end
      6'b001001: begin  // addiu
        AluOP = `ADD;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b0;

      end
      6'b001100: begin  // andi
        AluOP = `AND;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b0;

      end
      6'b001101: begin  // ori
        AluOP = `OR;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b0;

      end
      6'b001110: begin  // xori
        AluOP = `XOR;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b0;

      end
      6'b001111: begin  // lui
        AluOP = `LUI;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'bx;

      end
      6'b000100: begin  // beq
        AluOP = `SUB;
        RegDst = 1'bx;
        ALUSrc = 1'b0;
        MemtoReg = 1'bx;
        RegWrite = 1'b0;
        MemWrite = 1'b0;
        SZEn = 1'b1;

      end
      6'b000101: begin  // bne
        AluOP = `SUB;
        RegDst = 1'bx;
        ALUSrc = 1'b0;
        MemtoReg = 1'bx;
        RegWrite = 1'b0;
        MemWrite = 1'b0;
        SZEn = 1'b1;
      end
      6'b100011: begin  // lw
        AluOP = `ADD;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b1;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b1;

      end
      6'b101011: begin  // sw
        AluOP = `ADD;
        RegDst = 1'bx;
        ALUSrc = 1'b1;
        MemtoReg = 1'bx;
        RegWrite = 1'b0;
        MemWrite = 1'b1;
        SZEn = 1'b1;

      end
      6'b001010: begin  // slti
        AluOP = `SLT;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b1;

      end
      6'b001011: begin  // sltiu
        AluOP = `SLTU;
        RegDst = 1'b0;
        ALUSrc = 1'b1;
        MemtoReg = 1'b0;
        RegWrite = 1'b1;
        MemWrite = 1'b0;
        SZEn = 1'b0;

      end

    endcase


    //      YOU COMPLETE THE REST


  end



  // DATA PATH STARTS HERE

  wire [31:0] PCplus4 = PC + 4'h4;

  wire [31:0] WD = MemtoReg ? MemReadData : AluResult;

  wire [ 4:0] WR = RegDst ? instr[15:11] : instr[20:16];

  wire [31:0] Imm32 = SZEn ? {{16{instr[15]}}, instr[15:0]} : {16'h0, instr[15:0]};
  // ZSEn: 1 sign extend, 0 zero extend

  wire [31:0] PCbranch = PCplus4 + (Imm32 << 2);


  always @(posedge clk)
    if (reset) PC <= 32'h0;
    else PC <= PCSrc ? PCbranch : PCplus4;

  //==========================================================//
  //	instantiated modules
  //==========================================================//

  // Register File

  reg_file rf (
      .write(RegWrite),
      .RR1  (instr[25:21]),
      .RR2  (instr[20:16]),
      .*
  );

  my_alu alu (
      .Op(AluOP),
      .A (RD1),
      .B (ALUSrc ? Imm32 : RD2),
      .X (AluResult),
      .Z (AluZero)
  );

  //	Instruction Memory
  async_mem imem  // keep the exact instance name
  (
      .clk       (1'b0),
      .write     (1'b0),   // no write for instruction memory
      .address   (PC),     // address instruction memory with pc
      .write_data(32'bx),
      .read_data (instr)
  );

  // Data Memory
  async_mem dmem  // keep the exact instance name
  (
      .clk       (clk),
      .write     (MemWrite),
      .address   (AluResult),
      .write_data(RD2),
      .read_data (MemReadData)
  );

endmodule


//===============================================================================

module my_alu (
    input  [ 3:0] Op,
    input  [31:0] A,
    input  [31:0] B,
    output [31:0] X,
    output        Z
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
      `LUI: x = {B[15:0], 16'h0};
      default: x = 32'hxxxxxxxx;
    endcase

  assign X = x;
  assign Z = x == 32'h00000000;

endmodule

//===============================================================================

