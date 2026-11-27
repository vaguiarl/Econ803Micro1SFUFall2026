import Std

/-!
# One market, two holding updates

This classroom example expands the rejection finality illustration in Victor H.
Aguiar and Dian Hong, *The Attention Cost of Stable Matching*, to three pairs.
It checks the LA-DA holding rule for specified changes in consideration.
The screens below are inputs to the example. The paper also studies a serial
recommendation procedure that generates its own screens.

A, B, C propose to X, Y, Z. All partners are acceptable and each side has
strict preferences. Receivers hold at most one proposer. The application ledger
persists across screens. Assume the comparisons and execution permissions needed
to clear the eligible applications are available.
-/
namespace MatchingDemo

abbrev Person := Fin 3
abbrev Edge := Person × Person
abbrev Graph := List Edge
abbrev Holding := Person → Option Person  -- receiver ↦ proposer held

abbrev A : Person := 0
abbrev B : Person := 1
abbrev C : Person := 2
abbrev X : Person := 0
abbrev Y : Person := 1
abbrev Z : Person := 2

def people : List Person := [0, 1, 2]

def choices (m : Person) : List Person :=
  if m = C then [Z, X, Y] else [X, Y, Z]

def priorities (w : Person) : List Person :=
  if w = X then [B, A, C] else if w = Y then [A, B, C] else [C, A, B]

/-- Being unmatched ranks below all three partners. Lower rank is better. -/
def rank (order : List Person) (partner : Option Person) : Nat :=
  match partner with
  | none => 3
  | some i => order.idxOf i

def partnerOf (h : Holding) (m : Person) : Option Person :=
  people.find? fun w => h w == some m

structure State where
  held : Holding
  tried : List Edge

def initial : State := ⟨fun _ => none, []⟩

/-- Scan free proposers in A,B,C order. A proposer tries the best eligible
receiver they have yet to try. The receiver keeps the better of two offers. -/
def next (g : Graph) (s : State) : Option State := do
  let (m,w) ← people.findSome? fun m => do
    if (partnerOf s.held m).isSome then none else
      let w ← (choices m).find? fun w => g.contains (m,w) && !s.tried.contains (m,w)
      pure (m,w)
  let newHeld := if rank (priorities w) (some m) < rank (priorities w) (s.held w)
    then fun v => if v = w then some m else s.held v
    else s.held
  return ⟨newHeld, (m,w) :: s.tried⟩

/-- Nine pairs allow at most nine distinct proposals. Exhausting the budget
while a proposal is still possible returns `none`, so no timeout can appear as
a successful DA outcome. -/
def untilSettled (g : Graph) (fuel : Nat) (s : State) : Option State :=
  match next g s with
  | none => some s
  | some s' => match fuel with
    | 0 => none
    | n+1 => untilSettled g n s'

def da (g : Graph) : Option State := untilSettled g 9 initial

/-- Return each proposer's partner in A,B,C order. An outer `none` is a timeout. -/
def outcomes (g : Graph) : Option (List (Option Person)) := do
  let s ← da g
  return people.map (partnerOf s.held)

def full : Graph := people.flatMap fun m => people.map fun w => (m,w)

/-- A valid application executes exactly when the pair is also considered.
All pairs in this example are mutually acceptable. -/
def eligible (screen ledger : Graph) : Graph := screen.filter ledger.contains

def applications₀ : Graph := [(A,X), (B,X), (C,Z)]
def applications₁ : Graph := (A,Y) :: applications₀
def applications₂ : Graph := (B,Y) :: applications₁

def screen₁ : Graph := [(A,Y), (B,X), (C,Z)]
def screen₂ : Graph := [(A,X), (A,Y), (B,Y), (C,Z)]
def active₂ : Graph := eligible screen₂ applications₂

/-- Given an assignment represented by receiver holdings, a pair blocks when
it belongs to the test graph and both endpoints strictly prefer each other. -/
def blocks (g : Graph) (h : Holding) (m w : Person) : Prop :=
  (m,w) ∈ g ∧ rank (choices m) (some w) < rank (choices m) (partnerOf h m) ∧
  rank (priorities w) (some m) < rank (priorities w) (h w)

/-- A finite check of feasibility, one-to-one assignment, and every possible
blocking pair. A vacant receiver or an unmatched proposer is allowed. -/
def stable (g : Graph) (h : Holding) : Prop :=
  (∀ w m : Person, h w = some m → (m,w) ∈ g) ∧
  (∀ w v m : Person, h w = some m → h v = some m → w = v) ∧
  (∀ m w : Person, ¬ blocks g h m w)

instance (g : Graph) (h : Holding) (m w : Person) : Decidable (blocks g h m w) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))
instance (g : Graph) (h : Holding) : Decidable (stable g h) :=
  by
    unfold stable
    exact instDecidableAnd

/-- A property of the actual terminal DA state. A timeout fails the property. -/
def daStable (runGraph testGraph : Graph) : Bool :=
  match da runGraph with
  | none => false
  | some s => decide (stable testGraph s.held)

def daBlock (runGraph testGraph : Graph) (m w : Person) : Bool :=
  match da runGraph with
  | none => false
  | some s => decide (blocks testGraph s.held m w)

-- Classical benchmark. X chooses B over A, and A moves to Y.
theorem full_DA : outcomes full = some [some Y, some X, some Z] ∧
    daStable full full = true := by decide

-- The initial competing applications leave A free. Once A applies to Y,
-- the first holding on the specified screen matches the ordinary DA outcome.
theorem first_holdings : outcomes applications₀ = some [none, some X, some Z] ∧
    outcomes (eligible screen₁ applications₁) = some [some Y, some X, some Z] := by decide

-- X returns to A's screen and leaves B's screen. B newly applies to Y.
-- Reuse A's earlier application to X. The only new ledger entry is (B,Y).
theorem reengagement : active₂ = screen₂ ∧
    outcomes active₂ = some [some X, some Y, some Z] ∧
    daStable active₂ screen₂ = true := by decide

-- B and X would choose each other in the full market.
theorem primitive_block : daBlock active₂ full B X = true ∧
    daStable active₂ full = false := by decide

-- Counterfactual: permanently discard A's rejected X application. With no
-- resubmission A takes Y, B is unmatched, and (A,X) blocks on the final screen.
def forgotten : Graph := eligible screen₂ (applications₂.erase (A,X))
theorem forgetting : outcomes forgotten = some [some Y, none, some Z] ∧
    daBlock forgotten screen₂ A X = true := by decide

#eval outcomes full
#eval outcomes active₂
#eval outcomes forgotten
#print axioms full_DA
#print axioms first_holdings
#print axioms reengagement
#print axioms primitive_block
#print axioms forgetting

end MatchingDemo
