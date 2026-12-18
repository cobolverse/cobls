       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007000-92.
      *> crustsmith seed=7000
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-370.
       OBJECT-COMPUTER. X86-64.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WS-FIL-WRX67 ASSIGN TO "COBRAND-00007000-92.DAT".
           SELECT WS-SRT-DSD33 ASSIGN TO "COBRAND-00007000-92S.SRT".
           SELECT WS-SIN-QTB5 ASSIGN TO "COBRAND-00007000-92IN.DAT".
           SELECT WS-SOU-NDG97 ASSIGN TO "COBRAND-00007000-92OUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD WS-FIL-WRX67.
       01 WS-REC-ZAE59 PIC X(22).
       SD WS-SRT-DSD33.
       01 WS-SRCD-WHT52 PIC X(20).
       FD WS-SIN-QTB5.
       01 WS-SRIN-MMX75 PIC X(20).
       FD WS-SOU-NDG97.
       01 WS-SROUT-LWN38 PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-NUM-JDM51 PIC 999V99 PACKED-DECIMAL VALUE 370.44.
       01 WS-NUM-ENR97 PIC S9(1) BINARY VALUE 0.
               88 WS-CND-LTZ94 VALUE 1.
       01 WS-NUM-CWP43 PIC S9(3) VALUE 966.
       01 WS-NUM-NGE27 PIC S9(4) VALUE 3871.
       01 WS-NUM-WAA43 PIC S9(7) VALUE 7173375.
       01 WS-CTR-MHX12 PIC 9(5) VALUE 0.
       01 WS-CTR-USR51 PIC 9(5) VALUE 0.
       01 WS-TXT-QRT53 PIC X(6) VALUE "TAX".
       01 WS-TXT-FYV49 PIC X(12) VALUE SPACES.
       01 WS-GRP-PLP77.
               05 WS-ROW-HFK66 OCCURS 4 TIMES.
                  10 WS-ARR-MYH83-ITEM PIC 99999.
                  10 FILLER PIC X(4).
       01 WS-SUB-XLK78 PIC 9(3) VALUE 0.
       01 WS-GRP-GST33.
               05 WS-ROW-ERJ73 OCCURS 5 TIMES.
                  10 WS-ARR-QNH98-ITEM PIC 99999.
                  10 FILLER PIC X(2).
       01 WS-SUB-NWT51 PIC 9(3) VALUE 0.
       01 WS-EOF-GUJ41 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
        MAIN-SECT SECTION.
            OPEN OUTPUT WS-FIL-WRX67.
            MOVE "TAX" TO WS-REC-ZAE59.
            WRITE WS-REC-ZAE59.
            CLOSE WS-FIL-WRX67.
            OPEN INPUT WS-FIL-WRX67.
            MOVE 0 TO WS-EOF-GUJ41.
            READ WS-FIL-WRX67
                AT END MOVE 1 TO WS-EOF-GUJ41
            END-READ
            IF WS-EOF-GUJ41 = 0
                DISPLAY "REC: " WS-REC-ZAE59
            END-IF
            CLOSE WS-FIL-WRX67.
            PERFORM UNTIL WS-CTR-MHX12 > 6
                PERFORM VARYING WS-SUB-XLK78 FROM 1 BY 2 UNTIL
                        WS-SUB-XLK78 > 4
                    IF WS-TXT-FYV49 IS EQUAL TO "CUSTOMER"
                        INSPECT WS-TXT-FYV49 TALLYING WS-NUM-CWP43 FOR
                                ALL "5"
                        MOVE 683.68 TO WS-NUM-JDM51
                        COMPUTE WS-NUM-CWP43 =
                                WS-ARR-MYH83-ITEM(WS-SUB-XLK78) -
                                WS-NUM-NGE27 + 7988
                        ELSE
                        DISPLAY 1632
                    END-IF
                    MULTIPLY WS-ARR-MYH83-ITEM(WS-SUB-XLK78) BY
                            WS-NUM-NGE27 GIVING WS-NUM-NGE27
                END-PERFORM
                ADD 1 TO WS-CTR-MHX12
            END-PERFORM
            DISPLAY "PARTS" 7.
            IF WS-NUM-CWP43 IS GREATER THAN WS-NUM-ENR97
                EVALUATE WS-NUM-JDM51
                    WHEN 4892
                        DISPLAY 2841 WS-NUM-JDM51
                    WHEN 62
                        DISPLAY WS-CTR-MHX12 WS-NUM-WAA43
                    WHEN OTHER
                        MOVE WS-NUM-ENR97 TO WS-NUM-WAA43
                END-EVALUATE
                MOVE WS-TXT-QRT53 TO WS-TXT-FYV49
            END-IF
            ADD 0 TO WS-NUM-WAA43 GIVING WS-NUM-CWP43.
            PERFORM VARYING WS-SUB-XLK78 FROM 1 BY 2 UNTIL WS-SUB-XLK78
                    > 4
                SET WS-CND-LTZ94 TO TRUE
                STRING WS-TXT-QRT53 DELIMITED BY SIZE
                       "BALANCE" DELIMITED BY SIZE
                       INTO WS-TXT-QRT53
                END-STRING
                UNSTRING WS-TXT-QRT53 DELIMITED BY ALL "D"
                       INTO WS-TXT-QRT53 WS-TXT-FYV49
                END-UNSTRING
            END-PERFORM
            COMPUTE WS-NUM-WAA43 = (WS-NUM-JDM51 + 0 + 50).
            IF WS-TXT-FYV49 = "HEADER"
                IF WS-TXT-QRT53 IS EQUAL TO "ORDER"
                    COMPUTE WS-NUM-NGE27 = 8
                    ADD WS-NUM-ENR97 TO WS-NUM-WAA43 GIVING WS-NUM-ENR97
                    MOVE WS-NUM-ENR97 TO WS-NUM-WAA43
                    ELSE
                    PERFORM P02-LOGIC THRU P02-EXIT
                END-IF
                SUBTRACT 1 FROM WS-NUM-NGE27 GIVING WS-NUM-CWP43
            END-IF.
        S01-SECT SECTION.
        P01-LOGIC.
            OPEN OUTPUT WS-FIL-WRX67.
            MOVE "CUSTOMER" TO WS-REC-ZAE59.
            WRITE WS-REC-ZAE59.
            CLOSE WS-FIL-WRX67.
            OPEN INPUT WS-FIL-WRX67.
            MOVE 0 TO WS-EOF-GUJ41.
            READ WS-FIL-WRX67
                AT END MOVE 1 TO WS-EOF-GUJ41
            END-READ
            IF WS-EOF-GUJ41 = 0
                DISPLAY "REC: " WS-REC-ZAE59
            END-IF
            CLOSE WS-FIL-WRX67.
            ADD WS-NUM-NGE27 TO WS-NUM-ENR97.
            IF WS-NUM-CWP43 IS GREATER THAN 8
                GO TO P01-EXIT
            END-IF
            DISPLAY "FIELD".
            OPEN OUTPUT WS-SIN-QTB5.
            MOVE "SUM" TO WS-SRIN-MMX75.
            WRITE WS-SRIN-MMX75.
            MOVE "CUSTOMER" TO WS-SRIN-MMX75.
            WRITE WS-SRIN-MMX75.
            MOVE "INVOICE" TO WS-SRIN-MMX75.
            WRITE WS-SRIN-MMX75.
            MOVE "FIELD" TO WS-SRIN-MMX75.
            WRITE WS-SRIN-MMX75.
            CLOSE WS-SIN-QTB5.
            SORT WS-SRT-DSD33 ASCENDING KEY WS-SRCD-WHT52 USING
                    WS-SIN-QTB5 GIVING WS-SOU-NDG97.
            MOVE "TRAILE" TO WS-TXT-QRT53.
            PERFORM P02-LOGIC THROUGH P02-EXIT.
            SET WS-CND-LTZ94 TO TRUE.
            MOVE WS-NUM-JDM51 TO WS-NUM-JDM51.
            DISPLAY "DETAIL" WS-CTR-MHX12.
            EVALUATE WS-NUM-CWP43
                WHEN 26
                    DISPLAY WS-NUM-CWP43 900
                WHEN 2
                    ADD WS-NUM-ENR97 64 TO WS-NUM-JDM51
                WHEN 3122
                    MOVE "CODE" TO WS-TXT-QRT53
                WHEN OTHER
                    DISPLAY WS-NUM-JDM51 4
            END-EVALUATE
            COMPUTE WS-NUM-JDM51 = WS-NUM-CWP43 / 932 * (WS-NUM-JDM51 /
                    396).
            IF WS-CND-LTZ94
                GO TO P01-EXIT
            END-IF
            MOVE -6 TO WS-NUM-ENR97.
            DIVIDE 782 BY 6286 GIVING WS-NUM-CWP43.
            PERFORM P02-LOGIC THRU P02-EXIT.
        P01-EXIT.
            EXIT.
        P02-LOGIC.
            MOVE 2815 TO WS-NUM-NGE27.
            DIVIDE WS-NUM-JDM51 BY 247 GIVING WS-NUM-WAA43.
            PERFORM UNTIL WS-CTR-USR51 > 8
                INSPECT WS-TXT-QRT53 TALLYING WS-NUM-JDM51 FOR ALL "0"
                ADD 1 TO WS-CTR-USR51
            END-PERFORM.
        P02-EXIT.
            EXIT.
        PROGRAM-DONE SECTION.
            STOP RUN.
