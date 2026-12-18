       identification division.
       PROGRAM-ID. COBRAND-00007008-96.
      *> crustsmith seed=7008
       environment division.
       configuration section.
       object-computer. zseries.
       input-output section.
       file-control.
           select ws-fil-npv2 assign to "COBRAND-00007008-96.DAT".
           select ws-srt-ytf59 assign to "COBRAND-00007008-96S.SRT".
           select ws-sin-xkz71 assign to "COBRAND-00007008-96IN.DAT".
           select ws-sou-dml75 assign to "COBRAND-00007008-96OUT.DAT".
       data division.
       file section.
       fd ws-fil-npv2.
       01 ws-rec-vps8 pic x(17).
       sd ws-srt-ytf59.
       01 ws-srcd-gvk6 pic x(20).
       fd ws-sin-xkz71.
       01 ws-srin-twy38 pic x(20).
       fd ws-sou-dml75.
       01 ws-srout-mbn99 pic x(20).
       working-storage section.
       01 ws-num-zsb73 pic s9999 value -8301.
               88 ws-cnd-tmf88 value 1 thru 5.
       01 ws-num-fln89 binary-short value 7634.
       01 ws-num-ebw30 pic 9(5)v99 value 99286.54.
       01 ws-num-dna85 binary-double value 825537024117214204.
       01 ws-ctr-eph31 pic 9(5) value 0.
       01 ws-ctr-wlj99 pic 9(5) value 0.
       01 ws-ctr-ptr59 pic 9(5) value 0.
       01 ws-ctr-cxm1 pic 9(5) value 0.
       01 ws-txt-blf54 pic x(20) value "TOTAL".
       01 ws-txt-uwm63 pic x(10) value "ACCOUNT".
       01 ws-grp-seh64.
               05 ws-row-yrz53 occurs 7 times.
                  10 ws-arr-lwl11-item pic 9(5).
                  10 filler pic x(4).
       01 ws-sub-ukk58 pic 9(3) value 0.
       01 ws-grp-cvx83.
               05 ws-arr-syj77-item pic 9(2)v9 occurs 3 times.
       01 ws-sub-zmx92 pic 9(3) value 0.
       01 ws-rec-qxb42.
               05 ws-num-nch60 pic 9(5) value 26320.
               05 filler pic x(3) value all "-".
               05 ws-num-gme21 pic 9(5) value 4874.
               05 ws-num-tdj91 pic 9(4) value 4824.
               05 ws-num-lqv98 pic 9(4) value 3697.
               05 filler pic x(1) value all "-".
       01 ws-rec-guc77 value zero.
               05 ws-num-crt32 pic 9(5).
               05 filler pic x(3).
               05 ws-num-eqw20 pic 9(5).
               05 ws-num-lln52 pic 9(4).
               05 ws-num-qal20 pic 9(4).
               05 filler pic x(1).
       01 ws-ovl-aze60 redefines ws-rec-guc77.
               05 ws-ovx-jbn15 pic x(11).
               05 ws-ovx-vhj34 pic x(11).
       01 ws-eof-yvs89 pic 9 value 0.
       procedure division.
            open output ws-sin-xkz71.
            move "PAYMENT" to ws-srin-twy38.
            write ws-srin-twy38.
            move "BALANCE" to ws-srin-twy38.
            write ws-srin-twy38.
            move "RECORD" to ws-srin-twy38.
            write ws-srin-twy38.
            move "FIELD" to ws-srin-twy38.
            write ws-srin-twy38.
            close ws-sin-xkz71.
            sort ws-srt-ytf59 ascending key ws-srcd-gvk6 using
                    ws-sin-xkz71 giving ws-sou-dml75.
            subtract ws-num-tdj91 from ws-num-dna85.
            if ws-num-crt32 <= ws-num-lqv98
                perform until ws-ctr-eph31 > 8
                    display 714 1222
                    add 1 to ws-ctr-eph31
                end-perform
            end-if
            perform p01-logic thru p01-exit.
            open output ws-fil-npv2.
            move "TAX" to ws-rec-vps8.
            write ws-rec-vps8.
            close ws-fil-npv2.
            open input ws-fil-npv2.
            move 0 to ws-eof-yvs89.
            read ws-fil-npv2
                at end move 1 to ws-eof-yvs89
            end-read
            if ws-eof-yvs89 = 0
                display "REC: " ws-rec-vps8
            end-if
            close ws-fil-npv2.
            compute ws-num-ebw30 = (ws-num-dna85 + ws-num-nch60).
            compute ws-num-lqv98 = 67 / 664 * (4 / 7).
        *> smoke test
            move ws-txt-uwm63 to ws-ovx-vhj34.
            evaluate ws-num-nch60
                when 590
                    multiply ws-num-nch60 by ws-num-lqv98 giving
                            ws-num-lln52
                when 349
                    add 769 to ws-num-eqw20
                when other
                    move ws-txt-blf54 to ws-ovx-jbn15
            end-evaluate
            perform varying ws-sub-ukk58 from 1 by 1 until ws-sub-ukk58
                    > 7
                inspect ws-ovx-vhj34 tallying ws-num-crt32 for all "8"
            end-perform
            unstring ws-ovx-vhj34 delimited by all "T"
                   into ws-txt-blf54 ws-ovx-vhj34
            end-unstring
            string ws-txt-blf54 delimited by size
                   "PAYMENT" delimited by size
                   into ws-txt-blf54
            end-string
            move "SUM" to ws-txt-uwm63.
            if ws-num-tdj91 is greater than 5
                move ws-num-lqv98 to ws-num-zsb73
            end-if
            display "REPORT".
            perform varying ws-sub-ukk58 from 1 by 1 until ws-sub-ukk58
                    > 7
                compute ws-num-zsb73 = (ws-arr-lwl11-item(ws-sub-ukk58)
                        - ws-arr-lwl11-item(ws-sub-ukk58) / 173)
                set ws-cnd-tmf88 to true
                move ws-rec-qxb42 to ws-rec-guc77
            end-perform.
        p01-logic.
            if ws-num-ebw30 <= 848
                go to p01-exit
            end-if
            move 3648 to ws-num-lqv98.
            display "VALUE".
            perform varying ws-sub-zmx92 from 1 by 1 until ws-sub-zmx92
                    > 3
                display ws-num-dna85
            end-perform
            multiply ws-num-gme21 by ws-num-fln89 giving ws-num-eqw20.
            display 8509.
            perform until ws-ctr-wlj99 > 8
                set ws-cnd-tmf88 to true
                add 1 to ws-ctr-wlj99
            end-perform
            perform p03-logic.
            perform until ws-ctr-ptr59 > 6
                open output ws-fil-npv2
                move "VALUE" to ws-rec-vps8
                write ws-rec-vps8
                close ws-fil-npv2
                open input ws-fil-npv2
                move 0 to ws-eof-yvs89
                read ws-fil-npv2
                    at end move 1 to ws-eof-yvs89
                end-read
                if ws-eof-yvs89 = 0
                    display "REC: " ws-rec-vps8
                end-if
                close ws-fil-npv2
                if ws-cnd-tmf88
                    move ws-rec-guc77 to ws-rec-qxb42
                    set ws-cnd-tmf88 to true
                    add ws-num-nch60 to ws-num-eqw20
                    else
                    perform until ws-ctr-cxm1 > 7
                        move zero to ws-num-eqw20
                        add 1 to ws-ctr-cxm1
                    end-perform
                end-if
                add 1 to ws-ctr-ptr59
            end-perform.
        p01-exit.
            exit.
        p02-logic.
            compute ws-num-dna85 = ws-num-tdj91 + ws-ctr-ptr59 * 30 -
                    ws-num-ebw30.
            evaluate ws-num-qal20
                when 3
                    divide 128 by 27 giving ws-num-ebw30
                when 18
                    divide ws-ctr-eph31 by 8 giving ws-num-qal20
                when 392
                    display "TOTAL"
                when other
                    subtract 5566 from ws-num-ebw30 giving ws-num-lln52
            end-evaluate
            display ws-txt-uwm63.
        p03-logic.
            display 1010 5.
        p04-logic.
            if ws-num-gme21 >= ws-num-eqw20
                move ws-ovx-vhj34 to ws-ovx-vhj34
            end-if.
        p04-exit.
            exit.
        program-done.
            stop run.
