---- MODULE Contract ----
\* sync: 4830fe8ae7c054d3c65525a80618c270e762f57d
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@4830fe8
\* anchor accepted: verification/model.k:5@4830fe8
\* anchor post: verification/model.k:5@4830fe8
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,6,7}
Observed == {1,6,7}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@4830fe8
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
