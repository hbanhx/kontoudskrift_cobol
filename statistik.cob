       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPGAVE11.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INPUT-FILE-TRANSACTIONS
           ASSIGN TO "Transaktioner.txt"
           ORGANIZATION IS LINE SEQUENTIAL.

           SELECT OUTPUT-FILE
           ASSIGN TO "statistik.txt"
           ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD INPUT-FILE-TRANSACTIONS.
       01 INPUT-REC-TRANSACTION.
           COPY "transaction.cpy".
       
       FD OUTPUT-FILE.
       01 OUTPUT-REC                  PIC X(300).

       WORKING-STORAGE SECTION.
       01 WS-EOF-TRANSACTIONS         PIC X VALUE "N".
       01 WS-AMOUNT                   PIC S9(13)V99 VALUE ZEROS.
       01 WS-AMOUNT-LCY               PIC S9(13)V99 VALUE ZEROS.
       01 WS-BALANCE-LCY              PIC S9(13)V99 VALUE 0.
       01 WS-PREV-CPR-NO              PIC X(12) VALUE SPACES.
       01 WS-PREV-CUSTOMER-NAME       PIC X(30) VALUE SPACES.
       01 WS-FIRST                    PIC X VALUE "Y".
           
      *    ::::: 11.1.1 RANK :::::::::::::::::::::::::::::::::::::::::::

       01 WS-RANK-TABLE.
       05 WS-RANK                     OCCURS 3 TIMES.
       10 WS-RANK-CPR-NO              PIC X(12)  VALUE SPACES.
       10 WS-RANK-NAME                PIC X(30)  VALUE SPACES.
       10 WS-RANK-BALANCE-LCY         PIC S9(13)V99
                                         VALUE -9999999999999.99.
       01 WS-RANK-BALANCE-LCY-DP      PIC -ZZZ,ZZZ,ZZZ,ZZ9.99.
       01 WS-RANK-NUMBER              PIC 9 VALUE 0.
       01 WS-CPR-NO-BALANCE-LCY       PIC S9(13)V99 VALUE 0.
      
      *    ::::: 11.1.2 MONTHS :::::::::::::::::::::::::::::::::::::::::

       01 WS-MONTH-NAMES-VALUES.
       05 FILLER                      PIC X(9) VALUE "Januar".
       05 FILLER                      PIC X(9) VALUE "Februar".
       05 FILLER                      PIC X(9) VALUE "Marts".
       05 FILLER                      PIC X(9) VALUE "April".
       05 FILLER                      PIC X(9) VALUE "Maj".
       05 FILLER                      PIC X(9) VALUE "Juni".
       05 FILLER                      PIC X(9) VALUE "Juli".
       05 FILLER                      PIC X(9) VALUE "August".
       05 FILLER                      PIC X(9) VALUE "September".
       05 FILLER                      PIC X(9) VALUE "Oktober".
       05 FILLER                      PIC X(9) VALUE "November".
       05 FILLER                      PIC X(9) VALUE "December".

       01 WS-MONTH-NAMES REDEFINES WS-MONTH-NAMES-VALUES.
           05 WS-MONTH-NAME           PIC X(9) OCCURS 12 TIMES.
       01 WS-MONTH-NUMBER             PIC 9(2) VALUE ZEROS.

       01 WS-MONTH-TABLE.
       05 WS-MONTH                    OCCURS 12 TIMES.
       10 WS-MONTH-PMT-LCY-IN         PIC S9(13)V99 VALUE ZEROS.
       10 WS-MONTH-PMT-LCY-OUT        PIC S9(13)V99 VALUE ZEROS.
       10 WS-MONTH-PMT-LCY-TRF        PIC S9(13)V99 VALUE ZEROS.
       10 WS-MONTH-TYPE-IN-COUNT      PIC 9(9) VALUE ZEROS.
       10 WS-MONTH-TYPE-OUT-COUNT     PIC 9(9) VALUE ZEROS.
       10 WS-MONTH-TYPE-TRF-COUNT     PIC 9(9) VALUE ZEROS.
       
       01 WS-MAX-TYPE-NAME            PIC X(15) VALUE SPACES.
       01 WS-MAX-TYPE-COUNT           PIC 9(9) VALUE ZEROS.
       
       01 WS-MONTH-PMT-LCY-IN-DP  PIC ZZZ,ZZZ,ZZZ,ZZ9.99-.
       01 WS-MONTH-PMT-LCY-OUT-DP  PIC ZZZ,ZZZ,ZZZ,ZZ9.99-.
       01 WS-MONTH-PMT-LCY-TRF-DP     PIC ZZZ,ZZZ,ZZZ,ZZ9.99-.
       01 WS-MONTH-TYPE-IN-COUNT-DP   PIC Z(8)9.
       01 WS-MONTH-TYPE-OUT-COUNT-DP  PIC Z(8)9.
       01 WS-MONTH-TYPE-TRF-COUNT-DP  PIC Z(8)9.     
       01 WS-MAX-TYPE-COUNT-DP        PIC Z(8)9.                    

       01 WS-MONTH-LINE.
           05 FILLER                  PIC X(15).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(25). 
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(25). 
       

      *::::: 11.1.3 STORES :::::::::::::::::::::::::::::::::::::::::  

       01 WS-STORE-TABLE.
        05 WS-STORE                 OCCURS 50 TIMES.
         10 WS-STORE-NAME        PIC X(20).
         10 WS-STORE-COUNT       PIC 9(9).
         10 WS-STORE-SUM-LCY     PIC S9(13)V99.
       01 WS-STORE-USED                PIC 99 VALUE 0.
       01 WS-STORE-IX                  PIC 99 VALUE 0.
       01 WS-STORE-COUNT-DP       PIC Z(8)9.
         

      *::::: 11.1.4 TOP 5 STORES :::::::::::::::::::::::::::::::::::
       01 WS-STORE-RANK-TABLE.
        05 WS-STORE-RANK              OCCURS 5 TIMES.
         10 WS-STORE-RANK-NAME        PIC X(20)  VALUE SPACES.
         10 WS-STORE-RANK-SUM         PIC S9(13)V99
                                         VALUE -9999999999999.99.
       01 WS-SRN                      PIC 9 VALUE 0.
       01 WS-STORE-RANK-SUM-DP        PIC -ZZZ,ZZZ,ZZZ,ZZ9.99.
       01 WS-LINE                     PIC X(200) VALUE SPACES.


       PROCEDURE DIVISION.
      *    Handle transactions
           OPEN INPUT INPUT-FILE-TRANSACTIONS
           OPEN OUTPUT OUTPUT-FILE
           PERFORM UNTIL WS-EOF-TRANSACTIONS = "Y"
      
      *    Read each line from transaction file
                   READ INPUT-FILE-TRANSACTIONS
                   AT END
                       MOVE "Y" TO WS-EOF-TRANSACTIONS
                   NOT AT END
                   PERFORM CONVERT-AMOUNT-TO-LCY
                   PERFORM CONTROL-NEW-CPR-NO
                   PERFORM TRANSACTION-TYPE-PER-MONTH
                   PERFORM UPDATE-STORE

               END-READ
           END-PERFORM
       
      *    Handle last transaction
           IF WS-FIRST = "N"
               PERFORM LAST-TRANSACTION
           END-IF
           
           PERFORM DISPLAY-RANK
           MOVE SPACES TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM DISPLAY-MONTHS
           MOVE SPACES TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM DISPLAY-STORES
           MOVE SPACES TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM CREATE-STORE-RANK
   
           PERFORM DISPLAY-TOP-STORES
           MOVE SPACES TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM DISPLAY-TYPE-COUNT
           MOVE SPACES TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM DISLAY-TOP

           CLOSE INPUT-FILE-TRANSACTIONS
           CLOSE OUTPUT-FILE
           STOP RUN.



      *::::: METHODS :::::::::::::::::::::::::::::::::::::::::::::::::::
      
      *::::: AMOUNT-DKK ::::::::::::::::::::::::::::::::::::::::::::::::

       CONVERT-AMOUNT-TO-LCY.
           COMPUTE WS-AMOUNT = FUNCTION NUMVAL(AMOUNT-TEXT 
              OF INPUT-REC-TRANSACTION)

           EVALUATE CY OF INPUT-REC-TRANSACTION
              WHEN "USD"
                 COMPUTE WS-AMOUNT-LCY =
                    WS-AMOUNT * 6.8
              WHEN "EUR"
                 COMPUTE WS-AMOUNT-LCY =
                    WS-AMOUNT * 7.5
              WHEN OTHER
                 COMPUTE WS-AMOUNT-LCY = WS-AMOUNT
           END-EVALUATE
           EXIT.

       UPDATE-TOTALS.
           ADD WS-AMOUNT-LCY TO WS-BALANCE-LCY
           EXIT.


      *    LAST-TRANSACTION FINISH TOTALS
       LAST-TRANSACTION.
           PERFORM UPDATE-RANK
           EXIT.


      *    ::::: 11.1.1 RANK :::::::::::::::::::::::::::::::::::::::::::

      *    If CPR-NO changes check if it is the first or last 
      *    CPR-NO line
      *    if it is the last then update rank table
      *    If it is first then reset the balance to 50000
      *    and set first flag to NO (next read will be the 
      *    last line in CPR-NO)
       CONTROL-NEW-CPR-NO.
           IF CPR-NO OF INPUT-REC-TRANSACTION
              NOT = WS-PREV-CPR-NO
              IF WS-FIRST = "N"
                 PERFORM UPDATE-RANK
              END-IF

              MOVE 50000 TO WS-CPR-NO-BALANCE-LCY
              MOVE "N" TO WS-FIRST
              MOVE CPR-NO OF INPUT-REC-TRANSACTION
                 TO WS-PREV-CPR-NO
              MOVE CUSTOMER-NAME OF INPUT-REC-TRANSACTION
                 TO WS-PREV-CUSTOMER-NAME

           END-IF

      *    Reset on new CPR-NO
           ADD WS-AMOUNT-LCY TO WS-CPR-NO-BALANCE-LCY
           
           EXIT.

       UPDATE-RANK.
           EVALUATE TRUE
              WHEN WS-CPR-NO-BALANCE-LCY > WS-RANK-BALANCE-LCY(1)
                 MOVE WS-RANK(2) TO WS-RANK(3)
                 MOVE WS-RANK(1) TO WS-RANK(2)
                 MOVE 1 TO WS-RANK-NUMBER
              WHEN WS-CPR-NO-BALANCE-LCY > WS-RANK-BALANCE-LCY(2)
                 MOVE WS-RANK(2) TO WS-RANK(3)
                 MOVE 2 TO WS-RANK-NUMBER
              WHEN WS-CPR-NO-BALANCE-LCY > WS-RANK-BALANCE-LCY(3)
                 MOVE 3 TO WS-RANK-NUMBER
              WHEN OTHER
                 MOVE 0 TO WS-RANK-NUMBER
           END-EVALUATE

           IF WS-RANK-NUMBER > 0
              MOVE WS-PREV-CPR-NO 
                    TO WS-RANK-CPR-NO(WS-RANK-NUMBER)
              MOVE WS-PREV-CUSTOMER-NAME 
                    TO WS-RANK-NAME(WS-RANK-NUMBER)
              MOVE WS-CPR-NO-BALANCE-LCY 
                    TO WS-RANK-BALANCE-LCY(WS-RANK-NUMBER)
           END-IF
           EXIT.

       DISPLAY-RANK.
           MOVE SPACES TO OUTPUT-REC
           MOVE "Top 3 kunder med højeste saldo:" 
              TO OUTPUT-REC
           WRITE OUTPUT-REC
           PERFORM VARYING WS-RANK-NUMBER FROM 1 BY 1 
                 UNTIL WS-RANK-NUMBER > 3
              MOVE WS-RANK-BALANCE-LCY(WS-RANK-NUMBER) 
                 TO WS-RANK-BALANCE-LCY-DP
              MOVE SPACES TO OUTPUT-REC
              STRING
                 "CPR-NO: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(WS-RANK-CPR-NO(WS-RANK-NUMBER))
                    DELIMITED BY SIZE
                 ", Navn: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(WS-RANK-NAME(WS-RANK-NUMBER))
                    DELIMITED BY SIZE
                 ", Saldo: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(WS-RANK-BALANCE-LCY-DP) 
                    DELIMITED BY SIZE
                 " DKK" 
                    DELIMITED BY SIZE
                 INTO OUTPUT-REC
              END-STRING
              WRITE OUTPUT-REC 
           END-PERFORM
           EXIT.


      *::::: 11.1.2 MONTHS :::::::::::::::::::::::::::::::::::::::::::::
           
       TRANSACTION-TYPE-PER-MONTH.
           MOVE DATETIME OF INPUT-REC-TRANSACTION(6:2)
              TO WS-MONTH-NUMBER
           
           EVALUATE TRANSACTION-TYPE OF INPUT-REC-TRANSACTION(1:3)
              WHEN "Ind" 

                 ADD WS-AMOUNT-LCY 
                    TO WS-MONTH-PMT-LCY-IN(WS-MONTH-NUMBER)
                   
                 ADD 1 TO WS-MONTH-TYPE-IN-COUNT(WS-MONTH-NUMBER)
               
              WHEN "Udb"
                   
                 ADD WS-AMOUNT-LCY 
                    TO WS-MONTH-PMT-LCY-OUT(WS-MONTH-NUMBER)

                 ADD 1 TO WS-MONTH-TYPE-OUT-COUNT(WS-MONTH-NUMBER)

              WHEN OTHER
                   
                 ADD WS-AMOUNT-LCY
                    TO WS-MONTH-PMT-LCY-TRF(WS-MONTH-NUMBER)

                 ADD 1 TO WS-MONTH-TYPE-TRF-COUNT(WS-MONTH-NUMBER)

           END-EVALUATE
           EXIT.
       
       DISPLAY-MONTHS.
           MOVE SPACES TO OUTPUT-REC
           
           MOVE "Måned" 
              TO WS-MONTH-LINE(1:15)

           MOVE "Indbetalinger (DKK)"
              TO WS-MONTH-LINE(17:25)

           MOVE "Udbetalinger (DKK)"
              TO WS-MONTH-LINE(44:25)
               
           MOVE WS-MONTH-LINE 
              TO OUTPUT-REC
           
           WRITE OUTPUT-REC
       
           PERFORM VARYING WS-MONTH-NUMBER FROM 1 BY 1 
                 UNTIL WS-MONTH-NUMBER > 12
       
              MOVE WS-MONTH-PMT-LCY-IN(WS-MONTH-NUMBER)
                 TO WS-MONTH-PMT-LCY-IN-DP
       
              MOVE WS-MONTH-PMT-LCY-OUT(WS-MONTH-NUMBER)
                 TO WS-MONTH-PMT-LCY-OUT-DP
       
              MOVE WS-MONTH-PMT-LCY-TRF(WS-MONTH-NUMBER)
                 TO WS-MONTH-PMT-LCY-TRF-DP
       
              MOVE SPACES TO OUTPUT-REC

              MOVE WS-MONTH-NAME(WS-MONTH-NUMBER)
                 TO WS-MONTH-LINE(1:15)

              MOVE WS-MONTH-PMT-LCY-IN-DP
                 TO WS-MONTH-LINE(17:25)

              MOVE WS-MONTH-PMT-LCY-OUT-DP
                 TO WS-MONTH-LINE(44:25)
                   
              MOVE FUNCTION TRIM(WS-MONTH-LINE) 
                 TO OUTPUT-REC
               
              WRITE OUTPUT-REC
           END-PERFORM
           EXIT.

      *::::: 11.1.3 STORES NUMBER TRANSACTIONS :::::::::::::::::::::::::
       
       UPDATE-STORE.
           PERFORM VARYING WS-STORE-IX FROM 1 BY 1
                 UNTIL WS-STORE-IX > WS-STORE-USED
                 OR 
                 WS-STORE-NAME(WS-STORE-IX) =
                    STORE OF INPUT-REC-TRANSACTION
              CONTINUE
           END-PERFORM

           IF WS-STORE-IX > WS-STORE-USED
              IF WS-STORE-USED >= 50
                 EXIT PARAGRAPH
              END-IF
              ADD 1 TO WS-STORE-USED
              MOVE STORE OF INPUT-REC-TRANSACTION
                 TO WS-STORE-NAME(WS-STORE-IX)
           END-IF

           ADD 1 TO WS-STORE-COUNT(WS-STORE-IX)

           ADD WS-AMOUNT-LCY
              TO WS-STORE-SUM-LCY(WS-STORE-IX)
           EXIT.


       DISPLAY-STORES.
           MOVE SPACES TO WS-LINE
           MOVE "Butik" TO WS-LINE(1:20)
           MOVE "Antal transaktioner" TO WS-LINE(23:19)
           MOVE SPACES TO OUTPUT-REC
           MOVE WS-LINE TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM VARYING WS-STORE-IX FROM 1 BY 1
                 UNTIL WS-STORE-IX > WS-STORE-USED

              MOVE WS-STORE-COUNT(WS-STORE-IX) 
                 TO WS-STORE-COUNT-DP

              MOVE SPACES TO WS-LINE

              MOVE FUNCTION TRIM(WS-STORE-NAME(WS-STORE-IX)) 
                 TO WS-LINE(1:20)

              MOVE FUNCTION TRIM(WS-STORE-COUNT-DP) 
                 TO WS-LINE(33:9)

              MOVE SPACES TO OUTPUT-REC
              MOVE WS-LINE TO OUTPUT-REC
              WRITE OUTPUT-REC
           END-PERFORM
           EXIT.


      *::::: 11.1.4 TOP 5 STORES TOTAL REVENUE :::::::::::::::::::::::::

      *Loop stores and insert into top 5

       CREATE-STORE-RANK.
           PERFORM VARYING WS-STORE-IX FROM 1 BY 1
              UNTIL WS-STORE-IX > WS-STORE-USED
              PERFORM UPDATE-STORE-RANK
           END-PERFORM
           EXIT.

       UPDATE-STORE-RANK.
           EVALUATE TRUE
              WHEN WS-STORE-SUM-LCY(WS-STORE-IX) >
                    WS-STORE-RANK-SUM(1)
                 MOVE WS-STORE-RANK(4) TO WS-STORE-RANK(5)
                 MOVE WS-STORE-RANK(3) TO WS-STORE-RANK(4)
                 MOVE WS-STORE-RANK(2) TO WS-STORE-RANK(3)
                 MOVE WS-STORE-RANK(1) TO WS-STORE-RANK(2)
                 MOVE 1 TO WS-SRN
              WHEN WS-STORE-SUM-LCY(WS-STORE-IX) >
                    WS-STORE-RANK-SUM(2)
                 MOVE WS-STORE-RANK(4) TO WS-STORE-RANK(5)
                 MOVE WS-STORE-RANK(3) TO WS-STORE-RANK(4)
                 MOVE WS-STORE-RANK(2) TO WS-STORE-RANK(3)
                 MOVE 2 TO WS-SRN
              WHEN WS-STORE-SUM-LCY(WS-STORE-IX) >
                    WS-STORE-RANK-SUM(3)
                 MOVE WS-STORE-RANK(4) TO WS-STORE-RANK(5)
                 MOVE WS-STORE-RANK(3) TO WS-STORE-RANK(4)
                 MOVE 3 TO WS-SRN
              WHEN WS-STORE-SUM-LCY(WS-STORE-IX) >
                    WS-STORE-RANK-SUM(4)
                 MOVE WS-STORE-RANK(4) TO WS-STORE-RANK(5)
                 MOVE 4 TO WS-SRN
              WHEN WS-STORE-SUM-LCY(WS-STORE-IX) >
                    WS-STORE-RANK-SUM(5)
                 MOVE 5 TO WS-SRN
              WHEN OTHER
                 MOVE 0 TO WS-SRN
           END-EVALUATE
           IF WS-SRN > 0
              MOVE WS-STORE-NAME(WS-STORE-IX)
                 TO WS-STORE-RANK-NAME(WS-SRN)
              MOVE WS-STORE-SUM-LCY(WS-STORE-IX)
                 TO WS-STORE-RANK-SUM(WS-SRN)

           END-IF
           EXIT.

       DISPLAY-TOP-STORES.
      
           MOVE SPACES TO WS-LINE
           MOVE "Butik" TO WS-LINE(1:20)
           MOVE "Omsætning i DKK" TO WS-LINE(23:20)
           MOVE WS-LINE TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM VARYING WS-SRN FROM 1 BY 1
                 UNTIL WS-SRN > 5
              IF WS-STORE-RANK-NAME(WS-SRN) NOT = SPACES
                 MOVE WS-STORE-RANK-SUM(WS-SRN) 
                    TO WS-STORE-RANK-SUM-DP
                 MOVE SPACES TO OUTPUT-REC
                 MOVE FUNCTION TRIM(WS-STORE-RANK-NAME(WS-SRN))
                    TO WS-LINE(1:20)
  
                 MOVE FUNCTION TRIM(WS-STORE-RANK-SUM-DP)
                    TO WS-LINE(23:20)

                 MOVE WS-LINE TO OUTPUT-REC
                 WRITE OUTPUT-REC
              END-IF
           END-PERFORM
           EXIT.

       MAX-TYPE-MONTH.
           MOVE "Indbetaling" TO WS-MAX-TYPE-NAME
           MOVE WS-MONTH-TYPE-IN-COUNT(WS-MONTH-NUMBER)
              TO WS-MAX-TYPE-COUNT

           IF WS-MONTH-TYPE-OUT-COUNT(WS-MONTH-NUMBER) > 
                 WS-MAX-TYPE-COUNT
              MOVE "Udbetaling" TO WS-MAX-TYPE-NAME
              MOVE WS-MONTH-TYPE-OUT-COUNT(WS-MONTH-NUMBER)
                 TO WS-MAX-TYPE-COUNT
           END-IF

           IF WS-MONTH-TYPE-TRF-COUNT(WS-MONTH-NUMBER) > 
                 WS-MAX-TYPE-COUNT
              MOVE "Overførsel" TO WS-MAX-TYPE-NAME
              MOVE WS-MONTH-TYPE-TRF-COUNT(WS-MONTH-NUMBER)
                 TO WS-MAX-TYPE-COUNT
           END-IF
           EXIT.
           
       DISPLAY-TYPE-COUNT.
           MOVE SPACES TO WS-LINE
           MOVE "Måned" TO WS-LINE(1:15)
           MOVE "Maks type" TO WS-LINE(17:25)
           MOVE "Antal Transaktioner" TO WS-LINE(44:25)
           MOVE WS-LINE TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM VARYING WS-MONTH-NUMBER FROM 1 BY 1 
                 UNTIL WS-MONTH-NUMBER > 12

              PERFORM MAX-TYPE-MONTH
   
              MOVE SPACES TO WS-LINE
              MOVE WS-MONTH-NAME(WS-MONTH-NUMBER)
                 TO WS-LINE(1:15)
   
              IF WS-MAX-TYPE-COUNT = 0
                 MOVE "-" TO WS-LINE(17:25)
              ELSE
                 MOVE WS-MAX-TYPE-NAME TO WS-LINE(17:25)
                 MOVE WS-MAX-TYPE-COUNT
                    TO WS-MAX-TYPE-COUNT-DP
                 MOVE WS-MAX-TYPE-COUNT-DP
                    TO WS-LINE(44:10)
              END-IF
   
              MOVE WS-LINE TO OUTPUT-REC
              WRITE OUTPUT-REC
           END-PERFORM
           EXIT.

       DISLAY-TOP.
           MOVE SPACES TO WS-LINE
           MOVE "Måned" TO WS-LINE(1:15)
           MOVE "Ind" TO WS-LINE(17:25)
           MOVE "ud" TO WS-LINE(44:25)
           MOVE "ovf" TO WS-LINE(71:25)
           MOVE WS-LINE TO OUTPUT-REC
           WRITE OUTPUT-REC

           PERFORM VARYING WS-MONTH-NUMBER FROM 1 BY 1 
                 UNTIL WS-MONTH-NUMBER > 12
              MOVE WS-MONTH-TYPE-IN-COUNT(WS-MONTH-NUMBER)
                 TO WS-MONTH-TYPE-IN-COUNT-DP

              MOVE WS-MONTH-TYPE-OUT-COUNT(WS-MONTH-NUMBER)
                 TO WS-MONTH-TYPE-OUT-COUNT-DP

              MOVE WS-MONTH-TYPE-TRF-COUNT(WS-MONTH-NUMBER)
                 TO WS-MONTH-TYPE-TRF-COUNT-DP

              MOVE FUNCTION TRIM(WS-MONTH-NAME(WS-MONTH-NUMBER))
                 TO WS-LINE(1:15)

              MOVE FUNCTION
                 TRIM(WS-MONTH-TYPE-IN-COUNT-DP)
                 TO WS-LINE(17:25)

              MOVE WS-MONTH-TYPE-OUT-COUNT-DP
                 TO WS-LINE(44:25)

              MOVE WS-MONTH-TYPE-TRF-COUNT-DP
                 TO WS-LINE(71:25)

              MOVE WS-LINE TO OUTPUT-REC
              WRITE OUTPUT-REC
           END-PERFORM
           EXIT.
           