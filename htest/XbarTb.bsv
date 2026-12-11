package XbarTb;

import XbarCfg::*;
import Vector::*;
import RegIf::*;
import Fabric::*;
import Xbar::*;
import Fakes::*;

(* synthesize *)
module mkXbarTb(Empty);
  RegTarget#(AW, DW) s0 <- mkSlow(2);
  RegTarget#(AW, DW) s1 <- mkSlow(3);

  Vector#(2, SlowDevice#(AW, DW)) slaves = cons(
    slowDevice('h00, 'h10, s0, tagged Invalid),
    cons(slowDevice('h20, 'h10, s1, tagged Invalid), nil));

  FakeMgr m0 <- mkProg('h04, 'h11223344, 6, 0);
  FakeMgr m1 <- mkProg('h24, 'h55667788, 6, 1);
  Vector#(2, RegManager#(AW, DW)) mgrs = cons(m0.m, cons(m1.m, nil));

  mkRegXbarFabric(mgrs, slaves, True);

  // Also exercise static overlap detection and runtime decode helper.
  Vector#(2, XbarRule#(AW)) rset = cons(
    XbarRule { base: 'h00, span: 'h10 },
    cons(XbarRule { base: 'h20, span: 'h10 }, nil));

  Reg#(UInt#(16)) cyc <- mkReg(0);
  rule step;
    cyc <= cyc + 1;
    if (cyc > 2000) begin
      $display("FAIL XbarTb timeout");
      $finish(1);
    end
    if (m0.fin && m1.fin) begin
      Bool bad = m0.bad || m1.bad || xbarRulesOverlap(rset) ||
                 !isValid(xbarDecode(rset, 'h04)) ||
                 isValid(xbarDecode(rset, 'h40));
      if (bad) $display("FAILED");
      else $display("PASS XbarTb: M:N arbitration, mkChanCut, and address decode passed");
      $finish(bad ? 1 : 0);
    end
  endrule
endmodule

endpackage
