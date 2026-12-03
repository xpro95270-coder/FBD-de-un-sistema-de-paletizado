FUNCTION_BLOCK PalletTruck
  VAR_INPUT
    Enable : BOOL;
    Request : BOOL;
    Idle : BOOL;
    Grant : BOOL;
    PickBase : INT;
    PickStride : INT;
    WayBase : INT;
    WayOut : INT;
    WayMid : INT;
    WayIn : INT;
    DropBase : INT;
    Slots : INT;
  END_VAR
  VAR_OUTPUT
    Cmd : INT;
    Exec : BOOL;
    Fork : BOOL;
    Want : BOOL;
    Stepp : INT;
    Slot : INT;
    Done : BOOL;
  END_VAR
  VAR
    Moving : BOOL;
    Started : BOOL;
    Send : INT;
    wi : INT;
    Lift : TON;
    Drop : TON;
    pk : INT;
  END_VAR

IF Moving THEN
  IF NOT Idle THEN Started := TRUE; END_IF;
  IF Started THEN Exec := FALSE; END_IF;
  IF Started AND Idle THEN Moving := FALSE; END_IF;
END_IF;

Lift(IN := Enable AND (Stepp = 20) AND NOT Moving, PT := T#600ms);
Drop(IN := Enable AND (Stepp = 30) AND NOT Moving, PT := T#600ms);

(* this trip's pick: PickStride 0 picks from the same rows every trip; above 0, each trip's pick starts that many
   rows further on *)
pk :=PickBase + PickStride * Slot;
Send := -1;
IF Enable THEN
  CASE Stepp OF
    0:  IF Request AND Idle AND NOT Done THEN Want := TRUE;         Stepp := 5;  END_IF;
    5:  IF Grant THEN wi := 0;                                      Stepp := 6;  END_IF;
    6:  IF NOT Moving THEN
          IF wi < WayOut THEN  Send := WayBase + wi; wi := wi + 1;
          ELSE                 Send := pk;                    Stepp := 12; END_IF;
        END_IF;
    12: IF NOT Moving THEN     Send := pk + 1;                Stepp := 14; END_IF;
    14: IF NOT Moving THEN     Send := pk + 2;                Stepp := 16; END_IF;
    16: IF NOT Moving THEN     Send := pk + 3;                Stepp := 20; END_IF;
    20: IF NOT Moving THEN
          Fork := TRUE;
          IF Lift.Q THEN       Send := pk + 4; wi := 0;       Stepp := 22; END_IF;
        END_IF;
    22: IF NOT Moving THEN
          IF wi < WayMid THEN  Send := WayBase + WayOut + wi; wi := wi + 1;
          ELSE                 Send := DropBase + 4 * Slot;         Stepp := 24; END_IF;
        END_IF;
    24: IF NOT Moving THEN     Send := DropBase + 4 * Slot + 1;     Stepp := 25; END_IF;
    25: IF NOT Moving THEN     Send := DropBase + 4 * Slot + 2;     Stepp := 30; END_IF;
    30: IF NOT Moving THEN
          Fork := FALSE;
          IF Drop.Q THEN       Send := DropBase + 4 * Slot + 3; wi := 0; Stepp := 32; END_IF;
        END_IF;
    32: IF NOT Moving THEN
          IF wi < WayIn THEN   Send := WayBase + WayOut + WayMid + wi; wi := wi + 1;
          ELSE
            Slot := Slot + 1;
            IF Slot > Slots - 1 THEN Slot := Slots - 1; Done := TRUE; END_IF;
            Send := 0;                                             Stepp := 40;
          END_IF;
        END_IF;
    40: IF NOT Moving THEN      Want := FALSE;                      Stepp := 0;  END_IF;
  END_CASE;
END_IF;
IF Send >= 0 THEN
  Cmd := Send; Exec := TRUE; Moving := TRUE; Started := FALSE;
END_IF;

END_FUNCTION_BLOCK