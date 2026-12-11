package Xbar;

import Vector::*;
import RegIf::*;
import Fabric::*;
import Waist::*;

typedef struct {
  Bit#(aw) base;
  Bit#(aw) span;
} XbarRule#(numeric type aw) deriving (Bits, Eq, FShow);

function Bool xbarMatch(Bit#(aw) addr, XbarRule#(aw) r) =
  (addr >= r.base) && (addr < (r.base + r.span));

function Bool xbarRulesOverlap(Vector#(n, XbarRule#(aw)) rset);
  Bool ov = False;
  for (Integer i = 0; i < valueOf(n); i = i + 1)
    for (Integer j = i + 1; j < valueOf(n); j = j + 1)
      if ((rset[i].base < rset[j].base + rset[j].span) &&
          (rset[j].base < rset[i].base + rset[i].span))
        ov = True;
  return ov;
endfunction

function Maybe#(Bit#(TLog#(n))) xbarDecode(Vector#(n, XbarRule#(aw)) rset, Bit#(aw) addr)
    provisos (Add#(1, _x, n));
  Maybe#(Bit#(TLog#(n))) hit = tagged Invalid;
  for (Integer i = 0; i < valueOf(n); i = i + 1)
    if (xbarMatch(addr, rset[i]))
      hit = tagged Valid fromInteger(i);
  return hit;
endfunction

// Composable M:N crossbar connecting M RegManagers to N SlowDevices with optional mkChanCut isolation.
module mkRegXbarFabric#(Vector#(m, RegManager#(aw, dw)) mgrs,
                        Vector#(n, SlowDevice#(aw, dw)) devs,
                        Bool withCut)(Empty)
    provisos (Add#(1, _m, m), Add#(1, _n, n));
  RegManager#(aw, dw) arb <- mkRegMux(mgrs);
  Vector#(n, Bit#(aw))           bases = newVector;
  Vector#(n, Bit#(aw))           spans = newVector;
  Vector#(n, RegTarget#(aw, dw)) ts    = newVector;
  for (Integer i = 0; i < valueOf(n); i = i + 1) begin
    bases[i] = devs[i].base;
    spans[i] = devs[i].span;
    ts[i]    = devs[i].regs;
  end
  RegTarget#(aw, dw) fab <- mkRegDemux(bases, spans, ts);
  if (withCut) begin
    RegTarget#(aw, dw) cut <- mkChanCut(fab);
    mkPipe(arb, cut);
  end else begin
    mkPipe(arb, fab);
  end
endmodule

endpackage
