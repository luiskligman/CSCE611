module cpu(input logic clk, input logic rst_n, input logic [17:0] io0_in, output logic [31:0] io2_out);
    //get program from memory
    logic [63:0] inst_ram [4095:0];
    initial $readmemh("instmem.dat",inst_ram);

    //Fetch stage variables
    logic stall_FETCH;
    logic [11:0] PC_FETCH; 
    
    //Execution stage variables
    logic alusrc_EX, 
          GPIO_we_EX, 
          regwrite_EX, 
          zero_EX, 
          stall_EX;
    logic alusrc_EX2, 
          GPIO_we_EX2, 
          regwrite_EX2, 
          zero_EX2;
    logic [1:0] regsel_EX, 
                regsel_EX2;
    logic [1:0] pcsrc_EX;
    logic [2:0] funct3_EX, 
                funct3_EX2;
    logic [3:0] aluop_EX, 
                aluop_EX2;
    logic [4:0] rd_EX, 
                rs1_EX, 
                rs2_EX, 
                rd_EX2, 
                rs1_EX2, 
                rs2_EX2;
    logic [6:0] opcode_EX, 
                funct7_EX, 
                opcode_EX2, 
                funct7_EX2;
    logic [11:0] immi_EX, 
                 immi_EX2, 
                 PC_EX, 
                 jalr_offset_EX, 
                 branch_addr_EX, 
                 jal_addr_EX, 
                 jalr_addr_EX;
    logic [12:0] branch_offset_EX;
    logic [19:0] immu_EX, immu_EX2;
    logic [20:0] jal_offset_EX;
    logic [31:0] inst1_EX, inst2_EX;
    logic [31:0] readdata1_EX, 
                 readdata2_EX, 
                 readdata3_EX, 
                 readdata4_EX, 
                 alu_result_EX, 
                 alu_result_EX2,
                 immi_signext_EX, 
                 immi_signext_EX2,
                 alu_B_EX, 
                 alu_B_EX2,
                 jalr_target_EX;

    // VLIW
    logic [63:0] instruction_EX;
    
    //Writeback stage variables
    logic regwrite_WB,
          regwrite_WB2;
    logic [1:0] regsel_WB,
                regsel_WB2;
    logic [4:0] rd_WB,
                rd_WB2;
    logic [11:0] PC_WB;
    logic [17:0] io0_in_WB;
    logic [19:0] immu_WB,
                 immu_WB2;
    logic [31:0] writedata_WB,
                 writedata_WB2, 
                 alu_result_WB,
                 alu_result_WB2;

    // split the word
    assign inst1_EX = instruction_EX[63:32];  // first instruction
    assign inst2_EX = instruction_EX[31:0];  // second instruction

    //sign extends immi for alu selection
    assign immi_signext_EX = {{20{immi_EX[11]}}, immi_EX};
    assign immi_signext_EX2 = {{20{immi_EX2[11]}}, immi_EX2};
    
    //assign addr for pc address
    assign branch_addr_EX = PC_EX + {branch_offset_EX[12],branch_offset_EX[12:2]};
    assign jal_addr_EX = PC_EX + jal_offset_EX[13:2];
    assign jalr_target_EX = readdata1_EX + {{20{jalr_offset_EX[11]}}, jalr_offset_EX};
    assign jalr_addr_EX = jalr_target_EX[13:2];  // drop last two bits means dividing by 4, converting to word address

    //Put fetched instruction to instruction in ex stage
    always_ff @(posedge clk) begin
        if (~rst_n) begin
            PC_FETCH <= 12'd0;
            PC_EX <= 12'd0;
            instruction_EX <= 64'd0;
            stall_EX <= 1'b0;
        end else begin
            PC_EX <= PC_FETCH;
            stall_EX <= stall_FETCH;
           
            case (pcsrc_EX)
                2'b00: PC_FETCH <= PC_FETCH + 12'd2;
                2'b01: PC_FETCH <= branch_addr_EX;
                2'b10: PC_FETCH <= jal_addr_EX;
                2'b11: PC_FETCH <= jalr_addr_EX;
            endcase

            if (stall_FETCH)
                instruction_EX <= 64'd0;
            else
                instruction_EX <= inst_ram[PC_FETCH[11:1]];
        end
    end

    //delays needed ex signals to wb
    always_ff @(posedge clk) begin
        if (~rst_n) begin
            rd_WB <= 5'd0;
            rd_WB2 <= 5'd0;
            regwrite_WB <= 1'b0;
            regwrite_WB2 <= 1'b0;
            regsel_WB <= 2'b0;
            regsel_WB2 <= 2'b0;
            io0_in_WB <= 18'b0;
            immu_WB <= 20'b0;
            immu_WB2 <= 20'b0;
            alu_result_WB <= 32'b0;
            alu_result_WB2 <= 32'b0;
            PC_WB <= 12'd0;
        end else begin
            rd_WB <= rd_EX;
            rd_WB2 <= rd_EX2;
            regwrite_WB <= regwrite_EX;
            regwrite_WB2 <= regwrite_EX2;
            regsel_WB <= regsel_EX;
            regsel_WB2 <= regsel_EX2;
            io0_in_WB <= io0_in;
            immu_WB <= immu_EX;
            immu_WB2 <= immu_EX2;
            alu_result_WB <= alu_result_EX;
            alu_result_WB2 <= alu_result_EX2;
            PC_WB <= PC_EX + 12'd2;  // skip two instructions
        end
    end

     //io2_out mux w/ GPIO_we enable
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            io2_out <= 32'd0;
        end else if (GPIO_we_EX2) begin
            io2_out <= readdata3_EX;
        end else if (GPIO_we_EX) begin
            io2_out <= readdata1_EX;
        end
    end

    //ALU mux
    assign alu_B_EX = alusrc_EX ? immi_signext_EX : readdata2_EX;
    assign alu_B_EX2 = alusrc_EX2 ? immi_signext_EX2 : readdata4_EX;

    //Register file write data mux
    always_comb begin
        case (regsel_WB)
            2'd0: writedata_WB = {14'b0, io0_in_WB};
            2'd1: writedata_WB = {immu_WB, 12'b0};
            2'd2: writedata_WB = alu_result_WB;
            2'd3: writedata_WB = {18'b0, PC_WB, 2'b00};  // return address for jal and jalr
            default: writedata_WB = 32'd0;
        endcase
    end

    always_comb begin
        case (regsel_WB2)
            2'd0: writedata_WB2 = {14'b0, io0_in_WB};  // csrrw: switches, zero extended to 32 bits
            2'd1: writedata_WB2 = {immu_WB2, 12'b0};  // lui: immediate in the top 20 bits
            2'd2: writedata_WB2 = alu_result_WB2;  // everything arithmetic
            // slot 2 can never hold a jump
            default: writedata_WB2 = 32'd0;
        endcase
    end

    //Wiring for decoder
    instruction_decoder decode (  // decoder for inst1
        .instruction_EX (inst1_EX),
        .opcode_EX (opcode_EX),
        .funct7_EX (funct7_EX),
        .rd_EX (rd_EX),
        .rs1_EX (rs1_EX),
        .rs2_EX (rs2_EX),
        .funct3_EX (funct3_EX),
        .immi_EX (immi_EX),
        .immu_EX (immu_EX),
        .branch_offset_EX(branch_offset_EX),
        .jal_offset_EX(jal_offset_EX),
        .jalr_offset_EX(jalr_offset_EX)
    );

    instruction_decoder decode2 (  // decoder for inst2
        .instruction_EX (inst2_EX),
        .opcode_EX (opcode_EX2),
        .funct7_EX (funct7_EX2),
        .rd_EX (rd_EX2),
        .rs1_EX (rs1_EX2),
        .rs2_EX (rs2_EX2),
        .funct3_EX (funct3_EX2),
        .immi_EX (immi_EX2),
        .immu_EX (immu_EX2),
        // slot 2 never branches, so leave these outputs unconnected
        .branch_offset_EX(),
        .jal_offset_EX(),
        .jalr_offset_EX()
    );

    //Wiring for control unit
    controlunit control (  // control unit for inst1
        .opcode_EX (opcode_EX),
        .funct7_EX (funct7_EX),
        .funct3_EX (funct3_EX),
        .alusrc_EX (alusrc_EX),
        .GPIO_we_EX (GPIO_we_EX),
        .regwrite_EX (regwrite_EX),
        .regsel_EX (regsel_EX),
        .aluop_EX (aluop_EX),
        .csr (immi_EX),
        .stall_EX(stall_EX),
        .R_EX(alu_result_EX),
        .pcsrc_EX(pcsrc_EX),
        .stall_FETCH(stall_FETCH)
    );

    controlunit control2 (  // control unit for inst2
        .opcode_EX (opcode_EX2),
        .funct7_EX (funct7_EX2),
        .funct3_EX (funct3_EX2),
        .alusrc_EX (alusrc_EX2),
        .GPIO_we_EX (GPIO_we_EX2),
        .regwrite_EX (regwrite_EX2),
        .regsel_EX (regsel_EX2),
        .aluop_EX (aluop_EX2),
        .csr (immi_EX2),
        .stall_EX(stall_EX),
        .R_EX(alu_result_EX2),
        .pcsrc_EX(),
        .stall_FETCH()
    );

    //Wiring for regfile
    regfile registers (
        .clk (clk),
        .we1 (regwrite_WB),
        .we2 (regwrite_WB2),
        .readaddr1 (rs1_EX),
        .readaddr2 (rs2_EX),
        .readaddr3 (rs1_EX2),
        .readaddr4 (rs2_EX2),
        .writeaddr1 (rd_WB),
        .writeaddr2 (rd_WB2),
        .writedata1 (writedata_WB),
        .writedata2 (writedata_WB2),
        .readdata1 (readdata1_EX),
        .readdata2 (readdata2_EX),
        .readdata3 (readdata3_EX),
        .readdata4 (readdata4_EX)
    );

    //Wiring for ALU
    alu do_math (
        .A (readdata1_EX),
        .B (alu_B_EX),
        .op (aluop_EX),
        .R (alu_result_EX),
        .zero(zero_EX) 
    );

    //Wiring for ALU
    alu do_math2 (
        .A (readdata3_EX),
        .B (alu_B_EX2),
        .op (aluop_EX2),
        .R (alu_result_EX2),
        .zero(zero_EX2) 
    );
endmodule