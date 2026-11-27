import Std

-- Can a budget of 10 cover a cost of 7?
#eval decide ((7 : Nat) ≤ 10)

-- Which rule lets us chain two inequalities?
#check Nat.le_trans

theorem budget_trans {cost income limit : Nat}
    (affordable : cost ≤ income) (cap : income ≤ limit) :
    cost ≤ limit := by
  apply Nat.le_trans affordable
  exact cap

#check budget_trans
