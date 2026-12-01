/* 32 x 32 register file implementation */

module regfile (

/**** inputs *****************************************************************/

	input logic [0:0 ] clk,		/* clock */
	input logic [0:0 ] we1, we2,		/* write enables: slot 1, slot 2 */
	input logic [4:0 ] readaddr1, readaddr2,		/* slot 1: rs1, rs2 */
	input logic [4:0 ] readaddr3, readaddr4, 		/* slot 2: rs1, rs2 */
	input logic [4:0 ] writeaddr1, writeaddr2,		/* write address */
	input logic [31:0] writedata1, writedata2,		/* write data */

/**** outputs ****************************************************************/

	output logic [31:0] readdata1, readdata2, readdata3, readdata4
);

logic [31:0] mem[31:0];

always_ff @(posedge clk) begin
	if (we1) mem[writeaddr1] <= writedata1;
	if (we2) mem[writeaddr2] <= writedata2;  // listed last, so slot 2 wins a tie
end

always_comb begin
	/* bypass registers to directly return what is being written */

	if (readaddr1 == 5'd0) readdata1 = 32'd0;
	/* if write port 2 is actually writing (we2), and the register it is writing to is the same one read 
	 * port 1 is asking for, then skip mem and hand back the value being written directly */
	else if (we2 && readaddr1 == writeaddr2) readdata1 = writedata2;
	else if (we1 && readaddr1 == writeaddr1) readdata1 = writedata1;
	else readdata1 = mem[readaddr1];

	if (readaddr2 == 5'd0) readdata2 = 32'd0;
	else if (we2 && readaddr2 == writeaddr2) readdata2 = writedata2;
	else if (we1 && readaddr2 == writeaddr1) readdata2 = writedata1;
	else readdata2 = mem[readaddr2];

	if (readaddr3 == 5'd0) readdata3 = 32'd0;
	else if (we2 && readaddr3 == writeaddr2) readdata3 = writedata2;
	else if (we1 && readaddr3 == writeaddr1) readdata3 = writedata1;
	else readdata3 = mem[readaddr3];

	if (readaddr4 == 5'd0) readdata4 = 32'd0;
	else if (we2 && readaddr4 == writeaddr2) readdata4 = writedata2;
	else if (we1 && readaddr4 == writeaddr1) readdata4 = writedata1;
	else readdata4 = mem[readaddr4];
end

endmodule
