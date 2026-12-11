module xbar_props (
  input logic        clk,
  input logic        rst_n,
  input logic [7:0]  addr,
  input logic        req_valid,
  input logic        req_write,
  input logic [31:0] req_wdata,
  input logic [3:0]  req_wstrb
);
  logic        h0, h1, rdy, rsp_valid;
  logic [32:0] rsp_raw;
  logic [44:0] req_packed;
  logic [2:0]  cyc;
  logic [31:0] sh0, sh1, exp_rd;
  logic        exp_rv, exp_err;

  assign req_packed = {addr, req_write, req_wdata, req_wstrb};

  mkXbarFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .hit0_a(addr),
    .hit0(h0),
    .hit1_a(addr),
    .hit1(h1),
    .EN_req(1'b1),
    .req_valid(req_valid),
    .req_r(req_packed),
    .RDY_req(),
    .ready(rdy),
    .rspValid(rsp_valid),
    .rsp(rsp_raw)
  );

  wire [31:0] rsp_rdata = rsp_raw[32:1];
  wire        rsp_err   = rsp_raw[0];

  initial cyc = 3'd0;
  always @(*) assume (rst_n == (cyc != 3'd0));

  always @(posedge clk) begin
    cyc <= (cyc == 3'd7) ? 3'd7 : (cyc + 3'd1);
    if (!rst_n) begin
      sh0     <= 32'd0;
      sh1     <= 32'd0;
      exp_rv  <= 1'b0;
      exp_err <= 1'b0;
      exp_rd  <= 32'd0;
    end else begin
      exp_rv <= req_valid;
      if (req_valid) begin
        if (addr < 8'h10) begin
          exp_err <= 1'b0;
          exp_rd  <= sh0;
          if (req_write) sh0 <= req_wdata;
        end else if (addr < 8'h20) begin
          exp_err <= 1'b0;
          exp_rd  <= sh1;
          if (req_write) sh1 <= req_wdata;
        end else begin
          exp_err <= 1'b1;
          exp_rd  <= 32'd0;
        end
      end
    end
  end

  always @(posedge clk) if (rst_n) begin
    p_decode_mutex:  assert (!(h0 && h1));
    p_unmapped_dec:  assert ((addr < 8'h20) || (!h0 && !h1));
    p_rsp_valid:     assert (rsp_valid == exp_rv);
    if (rsp_valid) begin
      p_unmapped_err: assert (rsp_err == exp_err);
      if (!rsp_err) p_routed_data: assert (rsp_rdata == exp_rd);
    end
  end
endmodule
