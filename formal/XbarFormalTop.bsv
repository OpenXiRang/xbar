package XbarFormalTop;

import Vector::*;
import RegIf::*;
import Fabric::*;
import Xbar::*;

interface XbarFormalIfc;
  (* always_ready *) method Bool hit0(Bit#(8) a);
  (* always_ready *) method Bool hit1(Bit#(8) a);
  method Action req(Bool valid, RegReq#(8, 32) r);
  (* always_ready *) method Bool        ready;
  (* always_ready *) method Bool        rspValid;
  (* always_ready *) method RegRsp#(32) rsp;
endinterface

(* synthesize *)
module mkXbarFormalTop(XbarFormalIfc);
  Vector#(2, XbarRule#(8)) rset = cons(
    XbarRule { base: 8'h00, span: 8'h10 },
    cons(XbarRule { base: 8'h10, span: 8'h10 }, nil));

  Vector#(2, Reg#(Bit#(32))) mem <- replicateM(mkReg(32'h0));
  function RegIf#(8, 32) mkWordSlave(Integer idx) = interface RegIf;
      method ActionValue#(RegRsp#(32)) access(RegReq#(8, 32) r);
        if (r.write) mem[idx] <= r.wdata;
        return regOk(mem[idx]);
      endmethod
    endinterface;

  Vector#(2, Device#(8, 32)) devs = cons(
    device(8'h00, 8'h10, mkWordSlave(0), tagged Invalid),
    cons(device(8'h10, 8'h10, mkWordSlave(1), tagged Invalid), nil));
  RegIf#(8, 32) raw <- mkFabric(devs);
  Reg#(Bool)         rv <- mkReg(False);
  Reg#(RegRsp#(32))  rx <- mkReg(unpack(0));

  method Bool hit0(Bit#(8) a) = xbarMatch(a, rset[0]);
  method Bool hit1(Bit#(8) a) = xbarMatch(a, rset[1]);
  method Action req(Bool valid, RegReq#(8, 32) r);
    if (valid) begin
      let res <- raw.access(r);
      rv <= True;
      rx <= res;
    end else begin
      rv <= False;
    end
  endmethod
  method Bool        ready    = True;
  method Bool        rspValid = rv;
  method RegRsp#(32) rsp      = rx;
endmodule

endpackage
