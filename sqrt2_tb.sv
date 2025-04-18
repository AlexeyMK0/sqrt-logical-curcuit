`include "sqrt2.sv"
`include "AdditionalCircuits/IsInf.sv"
// put your code here
module sqrt2_tb; 
	reg CLK;
	reg ENABLE;
	reg[15:0] io_data;
	wire[15:0] io_data_wire;
	reg[3:0] outputs;
	wire IS_NAN;
	wire IS_PINF;
	wire IS_NINF;
	wire RESULT;
	integer i;
	integer WA_cnt;
	reg [15:0] input_data [0:10];
	// {'h3c00, 'h3c01, 'h6c04, 'h68ff, 'h00ff, 'h1234, 'h0022, 'h8000, 'h0000, 'h7d30, 'h7c00};
	reg [15:0] expected_result [0:10];
	// {'h3c00, 'h3c00, 'h5401, 'h5252, 'h1bfb, 'h270b, 'h15d4, 'h8000, 'h0000, 'h7f30, 'h7c00};

	assign io_data_wire = io_data;

	sqrt2 sq(.IO_DATA(io_data_wire), .CLK(CLK), .ENABLE(ENABLE), .IS_NAN(IS_NAN), .IS_NINF(IS_NINF), .IS_PINF(IS_PINF), .RESULT(RESULT));
	initial begin
		$readmemh("input.txt", input_data);
		$readmemh("output.txt", expected_result);
		CLK = 0;
		ENABLE = 0;
		WA_cnt = 0;
		$display("Test\tInput\tExpected\tReal");
		for (i = 0; i < 11; i = i + 1) begin
			ENABLE = 1;
			io_data = input_data[i];
			#1;
			// clk 1
			#1;
			// clk 0
			io_data = 'hzzzz;
			while (~RESULT) begin
				#1;
			end
			$display("%0d\t%h\t%h\t\t%h", i, input_data[i], expected_result[i], io_data_wire);
			if (io_data_wire != expected_result[i]) begin
				$display("WA!!!");
				WA_cnt = WA_cnt + 1;
			end
			ENABLE = 0;
			if (CLK) begin
				#1;
			end
		end
		$display("total errors: %d", WA_cnt);
		$finish;
	end

	always #1 begin
		CLK = ~CLK;
	end

endmodule
