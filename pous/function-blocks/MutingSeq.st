FUNCTION_BLOCK MutingSeq
  VAR_INPUT
    Enable : BOOL;
    Ossd : BOOL;
    A1 : BOOL;
    A2 : BOOL;
    MaxTime : BOOL;
  END_VAR
  VAR_OUTPUT
    Clear : BOOL;
    Muted : BOOL;
    Expired : BOOL;
  END_VAR
  VAR
    State : INT;
    Broken : BOOL;
    Limite : TON;
  END_VAR

IF NOT Enable THEN
  State := 0;
ELSE
  CASE State OF
    0: IF A1 AND NOT A2 THEN State := 1; END_IF;
    1: IF NOT A1 THEN State := 0; ELSIF A2 THEN State := 2; Broken := FALSE; END_IF;
    2: IF NOT Ossd THEN Broken := TRUE; END_IF;
       IF Broken AND Ossd AND NOT (A1 OR A2) THEN State := 0; END_IF;
    9: IF NOT (A1 OR A2) THEN State := 0; END_IF;
  END_CASE;
END_IF;
Limite(IN := State = 2, PT := MaxTime);
IF Limite.Q THEN State := 9; END_IF;
Muted := State = 2;
Expired := State = 9;
Clear := Ossd OR Muted;

END_FUNCTION_BLOCK