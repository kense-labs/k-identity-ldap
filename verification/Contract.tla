---- MODULE Contract ----
\* sync: 6bc1ab93f9f6b616e10594287c0522f19bb699df
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6bc1ab9
\* anchor accepted: verification/model.k:5@6bc1ab9
\* anchor post: verification/model.k:5@6bc1ab9
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,6,7}
Observed == {1,6,7}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6bc1ab9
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
