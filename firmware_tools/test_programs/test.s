ORG 0
    ; Simple I/O test: read input, square it, halve it, display
    in  R3
    mul R3, R3
    mflo R3
    addi R4, R0, 2
    div R3, R4
    mflo R3
    out R3
    halt