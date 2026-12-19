package RobTracker;

import Vector::*;

// Tagged Reorder Buffer (ROB) preserving strict response order across out-of-order targets.
typedef struct {
  Bit#(iw) id;
  Bit#(dw) data;
  Bool     err;
} RobRsp#(numeric type iw, numeric type dw) deriving (Bits, Eq, FShow);

interface RobTrackerIfc#(numeric type depth, numeric type iw, numeric type dw);
  method Action                alloc(Bit#(iw) id);
  method Bool                  canAlloc;
  method Action                complete(Bit#(TLog#(depth)) slot, Bit#(dw) data, Bool err);
  method Bool                  headReady;
  method RobRsp#(iw, dw)       headRsp;
  method Action                pop;
  method Bit#(TLog#(depth))    allocSlot;
endinterface

module mkRobTracker(RobTrackerIfc#(depth, iw, dw))
    provisos (Add#(1, _d, depth), Log#(depth, sw));
  Vector#(depth, Reg#(Bool))     used <- replicateM(mkReg(False));
  Vector#(depth, Reg#(Bool))     done <- replicateM(mkReg(False));
  Vector#(depth, Reg#(Bit#(iw))) ids  <- replicateM(mkReg(0));
  Vector#(depth, Reg#(Bit#(dw))) dats <- replicateM(mkReg(0));
  Vector#(depth, Reg#(Bool))     errs <- replicateM(mkReg(False));
  Reg#(Bit#(sw)) head <- mkReg(0);
  Reg#(Bit#(sw)) tail <- mkReg(0);

  method Bool canAlloc = !used[tail];
  method Bit#(sw) allocSlot = tail;

  method Action alloc(Bit#(iw) id) if (!used[tail]);
    used[tail] <= True;
    done[tail] <= False;
    ids[tail]  <= id;
    tail <= (tail == fromInteger(valueOf(depth) - 1)) ? 0 : (tail + 1);
  endmethod

  method Action complete(Bit#(sw) slot, Bit#(dw) data, Bool err);
    if (used[slot]) begin
      done[slot] <= True;
      dats[slot] <= data;
      errs[slot] <= err;
    end
  endmethod

  method Bool headReady = used[head] && done[head];
  method RobRsp#(iw, dw) headRsp = RobRsp { id: ids[head], data: dats[head], err: errs[head] };

  method Action pop if (used[head] && done[head]);
    used[head] <= False;
    done[head] <= False;
    head <= (head == fromInteger(valueOf(depth) - 1)) ? 0 : (head + 1);
  endmethod
endmodule

endpackage
