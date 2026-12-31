**Bug found:** SLT gave the wrong result when the operands had different signs (sel=101 a=FF b=01: got 00, expected 01).  
**How:** All 4 failures were SLT with one negative and one positive input, which pointed to an unsigned comparison.  
**Fix:** Cast both operands with $signed() in the SLT line, then re-ran with 0 failures.
