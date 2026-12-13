SWAP = "RETURN '_t=' || ARG(2) || ';' ||" ,
              "ARG(2) || '=' || ARG(3) || ';' ||" ,
              "ARG(3) || '=_t'"

LOG  = "RETURN 'SAY TIME() ''[LOG]'' ' || ARG(2)"

x = 10; y = 99
INTERPRET M(SWAP, "x", "y")
INTERPRET M(LOG, "'Swapped x=' x 'y=' y")

EXIT

M: INTERPRET ARG(1)
