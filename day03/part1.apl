Solve ← {
  t ← ⊃⎕NGET ⍵
  0 = ⍴t: 0
  t ← t ~ ⎕UCS 13
  t ← (-+/∧\⌽t=⎕UCS 10) ↓ t
  0 = ⍴t: 0
  nl ← ⎕UCS 10
  w ← (⊃⍸t=nl) - 1
  r ← (+/t=nl) + (⊃⌽t) ≠ nl
  g ← ((r w)⍴t~nl) = '#'
  +/ {
    d ← ⍵
    c ← ((-d)↓g) ∧ (d↓g)
    +/, ((-d)↓⍉c) ∧ (d↓⍉c)
  } ¨ ⍳r-1
}
⎕← Solve (⊃⎕SH 'echo "$AOCDATA"')
