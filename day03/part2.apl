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
  p ← ↑⍸g
  n ← ⊃⍴p
  gv ← ,g
  Hit ← {
    i ← ⍵
    dr ← p[;1] - p[i;1]
    dc ← p[;2] - p[i;2]
    nz ← (dr≠0) ∨ (dc≠0)
    a1 ← p[i;1] - dc
    a2 ← p[i;2] + dr
    b1 ← p[;1] - dc
    b2 ← p[;2] + dr
    v1 ← (1≤a1) ∧ (a1≤r) ∧ (1≤a2) ∧ (a2≤w)
    v2 ← (1≤b1) ∧ (b1≤r) ∧ (1≤b2) ∧ (b2≤w)
    a1 ← r⌊1⌈a1
    a2 ← w⌊1⌈a2
    b1 ← r⌊1⌈b1
    b2 ← w⌊1⌈b2
    +/ nz ∧ v1 ∧ v2 ∧ gv[((a1-1)×w)+a2] ∧ gv[((b1-1)×w)+b2]
  }
  (+/ Hit ¨ ⍳n) ÷ 4
}
⎕← Solve (⊃⎕SH 'echo "$AOCDATA"')
