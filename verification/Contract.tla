---- MODULE Contract ----
\* sync: 08b5c3ee70daa31d8b65f28eac06d38b38a4a07f
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@08b5c3e
\* anchor accepted: verification/model.k:5@08b5c3e
\* anchor post: verification/model.k:5@08b5c3e
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,3,5,6,11,12}
Observed == {2,3,5,6,11,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@08b5c3e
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
