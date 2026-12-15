# Writing mathematics for a student working alone

A reader should be able to tell what the model assumes, what the result
establishes and how to reconstruct the step that makes the argument work.
The [live LyX file](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx)
is the source of the book. Edit there and regenerate the PDF.

## How to read a result

Cover the proof. Write down the objects you can choose, the constraints
and the conclusion. Try to make the conclusion false. Which assumption
rules out your example? Now read the proof and mark the line where the
author uses that assumption.

### Example from consumer theory

**Question.** Why would a consumer spend all her wealth if some goods have
no value to her?

**Definition.** A preference on a consumption set is locally nonsatiated if
every neighborhood of each feasible consumption bundle contains a strictly
preferred bundle in the consumption set.

**Proposition.** Let preferences on a consumption set be locally nonsatiated.
At fixed prices, every bundle that maximizes these preferences subject to
a linear budget constraint exhausts the budget.

**Proof.** Suppose a maximizing bundle costs strictly less than the consumer's
wealth. Expenditure is continuous, so every bundle sufficiently close to
the chosen bundle is affordable. Local nonsatiation supplies a strictly
preferred bundle in that neighborhood. This contradicts optimality. The
chosen bundle must therefore cost exactly the consumer's wealth.

**Check.** With one good, a unit price, wealth of two and utility
`u(x) = min(x, 1)`, the consumer can optimally spend one. Identify the
step that fails. At one unit no nearby bundle gives strictly higher utility.
Affordability still holds nearby.

**Read the stronger result.** In [the Lean proof](../formal/mel/Textbook/Duality.lean),
find `marshallian_to_hicksian`. The proof first considers *any* bundle that
reaches the chosen utility. If that bundle were cheaper than wealth, the same
argument would contradict optimality. Substituting the chosen bundle gives
budget exhaustion. Keeping the arbitrary bundle gives expenditure minimization.
Explain both conclusions before moving on.

## How to edit a chapter

1. Begin with a decision or a question. Introduce a symbol when the student
   needs it. Link its first substantive use to the glossary and keep its
   meaning fixed within the argument.
2. Give the definition its own paragraph. Keep the domain, quantifiers and
   defining condition together. Put motivation before the definition and
   examples or implications after it.
3. State the assumptions and the conclusion in the theorem. Distinguish
   existence from uniqueness, and one selection from the whole choice set.
   Name the object that varies in a comparative statics exercise.
4. Prove one implication at a time. Explain an inequality by naming the
   choice, constraint or assumption that gives it. Check equality cases
   before asserting strictness.
5. End with an economic interpretation or a short test. A tie, a boundary
   choice or a missing market often reveals what the theorem needs.
6. Check the [statement index](../formal/STATEMENTS.md). After a change to
   assumptions, definitions or notation, revisit every result that uses them.
   A proof can compile while answering a different economic question.

For the organization of definitions, results and proof in economic theory,
see William Thomson's [The Young Person's Guide to Writing Economic Theory](https://pubs.aeaweb.org/doi/10.1257/jel.37.1.157).
For writing complete mathematical sentences and keeping the reader oriented
through a calculation, see Francis Su's [Guidelines for Good Mathematical Writing](https://math.hmc.edu/su/wp-content/uploads/sites/10/2020/08/Guidelines-for-Good-Mathematical-Writing.pdf).
