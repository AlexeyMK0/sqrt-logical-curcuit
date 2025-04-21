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
	integer fd_input;
	integer fd_output;
	reg[15:0] input_data;
	reg[15:0] expected_result;
	
	reg [255:0] input_string;

	assign io_data_wire = io_data;

	sqrt2 sq(.IO_DATA(io_data_wire), .CLK(CLK), .ENABLE(ENABLE), .IS_NAN(IS_NAN), .IS_NINF(IS_NINF), .IS_PINF(IS_PINF), .RESULT(RESULT));
	initial begin
		CLK = 0;
		ENABLE = 0;
		WA_cnt = 0;
		fd_input = $fopen("test.txt", "r");
		$display("Test\tInput\tExpected\tReal");
		i = 0;
		while (!$feof(fd_input) && i < 30000 && WA_cnt < 20) begin
			$fgets(input_string, fd_input);
			// $display("input_string is: %s", input_string);
			$sscanf(input_string, "%h %h", input_data, expected_result);
			io_data = input_data;
			ENABLE = 1;
			// io_data = input_data[i];
			#1;
			// clk 1
			#1;
			// clk 0
			io_data = 'hzzzz;
			while (~RESULT) begin
				#1;
			end
			if (io_data_wire != expected_result) begin
				$display("%0d\t%h\t%h\t\t%h", i, input_data, expected_result, io_data_wire);
				$display("WA!!!");
				WA_cnt = WA_cnt + 1;
			end
			ENABLE = 0;
			if (CLK) begin
				#1;
			end
			i = i + 1;
		end
		$display("total tests: %d", i);
		$display("total errors: %d", WA_cnt);

		$finish;
	end

	always #1 begin
		CLK = ~CLK;
	end

endmodule
