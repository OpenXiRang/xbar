package QosArbTb;
import Vector::*;
import QosArb::*;
(* synthesize *)
module mkQosArbTb(Empty);
  rule run;
    Vector#(4, Bit#(4)) q = newVector;
    q[0] = 4'd1; q[1] = 4'd15; q[2] = 4'd4; q[3] = 4'd8;
    let g1 = qosPick(4'b1111, q, 4'b0000, 0);
    let g2 = qosPick(4'b1111, q, 4'b0001, 0); // ageForce breaks starvation for m0
    if (!g1.valid || g1.idx != 1 || g1.mask != 4'b0010) begin $display("FAIL QoS pick"); $finish(1); end
    if (!g2.valid || g2.idx != 0 || g2.mask != 4'b0001) begin $display("FAIL QoS ageForce"); $finish(1); end
    $display("PASS QosArbTb: Ssqosid priority & starvation-free ageForce verified");
    $finish(0);
  endrule
endmodule
endpackage
