      * A customer record; :P: is the field prefix.
       01 :P:-REC.
          05 :P:-ID          PIC 9(6).
          05 :P:-NAME        PIC X(30).
          05 :P:-BAL         PIC S9(7)V99 COMP-3.
          05 :P:-LIMIT       PIC S9(7)V99 COMP-3.
          05 :P:-FLAGS.
             10 :P:-ACTIVE   PIC X.
                88 :P:-IS-ACTIVE VALUE "Y".
             10 :P:-TIER     PIC 9.
          05 :P:-HIST OCCURS 12 TIMES INDEXED BY :P:-HX.
             10 :P:-MONTH-AMT PIC S9(5)V99 COMP-3.
             10 :P:-MONTH-CNT PIC 9(4) COMP.
