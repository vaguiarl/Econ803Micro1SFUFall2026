from pathlib import Path
import json,subprocess
ROOT=Path(__file__).parent
slides=json.loads((ROOT/'content.json').read_text())
assert slides[12]['title']=='A household with two members'
PIN='e32922f1c700f7a0f2571e6cf13a1be5fd5adbe5'
BASE=f'https://github.com/matheconlib/matheconlib/blob/{PIN}'
forms={
 'household_iff':r'\begin{gathered}\text{Collectively rationalizable observed splits}\\ \Longleftrightarrow\\ \mathrm{GARP}(D_A)\ \land\ \mathrm{GARP}(D_B)\end{gathered}',
 'necessity':r'\begin{gathered}p^t\cdot z\le p^t\cdot x_A^t\\ \Longrightarrow\quad (z,x_B^t)\text{ is household feasible}\\ \Longrightarrow\quad v_A(z)\le v_A(x_A^t).\end{gathered}',
 'alignment':r'\alpha_A\lambda_A^t=\alpha_B\lambda_B^t=\mu^t>0\quad\text{for every }t',
 'aggregate_cert':r'V^s\le V^t+\mu^t p^t\cdot(q^s-q^t),\quad V^t=\alpha_AU_A^t+\alpha_BU_B^t',
}
for name,eq in forms.items():
 p=ROOT/'formulas'/f'{name}.tex'
 p.write_text('\\documentclass[border=3pt]{standalone}\n\\usepackage{amsmath,amssymb,xcolor}\n\\definecolor{ink}{HTML}{17384D}\n\\begin{document}\n\\color{ink}$\\displaystyle '+eq+'$\n\\end{document}\n')
 subprocess.run(['pdflatex','-interaction=nonstopmode','-halt-on-error',p.name],cwd=p.parent,stdout=subprocess.DEVNULL,check=True)
 subprocess.run(['pdftocairo','-svg',str(p.with_suffix('.pdf')),str(p.with_suffix('.svg'))],check=True)
 for ext in ['.aux','.log']:p.with_suffix(ext).unlink(missing_ok=True)

model=slides[12]
theorem={'title':'A household GARP characterization','formula':'household_iff','formulaTop':150,'formulaHeight':230,'items':['Each member’s dataset uses common prices and that member’s own observed bundle.','Utilities are continuous, concave, and strictly increasing.','All observed allocations are Pareto efficient on the shared budget.'],'itemsTop':425,'notes':'Precise class theorem for finite nonempty observed private splits under the declared Dataset assumptions. The unrestricted aggregate-only collective model has a different CARP characterization. This is a formalization of a classical observed-split implication, not a claim of new economic theory. Relation to known personalized GARP: Cherchye, De Rock and Vermeulen (2007), https://doi.org/10.1111/j.1468-0262.2006.00757.x .'}
necessity={'title':'Necessity: keep the other member fixed','formula':'necessity','formulaTop':190,'formulaHeight':220,'items':['A strict improvement for A would be a Pareto improvement for the household.','So the same utility rationalizes A’s own observed budgets.','Apply ordinary Afriat necessity to A and B separately.'],'itemsTop':445,'notes':f'This direction is the main new class proof obligation. Weak utility maximization follows from exclusion of a strict affordable improvement, using the order on real numbers. For ordinary necessity reuse {BASE}/MathEconLib/RevealedPreference/Afriat.lean . Price positivity and Dataset hypotheses must be carried through.'}
data={'title':'The household data','kind':'table','values':[['Date','Prices pᵗ','A’s bundle','B’s bundle','A income','B income'],['0','(2, 1)','(1, 0)','(9, 0)','2','18'],['1','(1, 2)','(0, 9)','(0, 1)','18','2']],'items':['For each member, income is the value of that member’s own bundle.','Test member GARP from affordability comparisons before using utility levels.','Both household budgets have income 20.'],'notes':'Synthetic counterexample. The individual GARP relations go in opposite directions: A reveals date1 over date0; B reveals date0 over date1. Both have an expensive return, so each member satisfies GARP. A witness is UA=(0,20),lamA=(3,1); UB=(20,0),lamB=(1,3). The cross inequalities reduce to20<=21 and0<=3. Nonnegative corner bundles are allowed; each observed member bundle is nonzero.'}
aggregate={'title':'Household totals violate even WARP','kind':'table','values':[['Prices','Cost of q⁰','Cost of q¹'],['p⁰ = (2, 1)','20','10'],['p¹ = (1, 2)','10','20']],'items':['Total bundles are q⁰ = (10, 0) and q¹ = (0, 10).','At either date the other date’s total bundle is strictly cheaper.','Both members pass GARP, while the household totals fail WARP.'],'notes':'The table gives exact observed expenditures. At date0 q0 is chosen although q1 is strictly affordable; at date1 q1 is chosen although q0 is strictly affordable. This creates a strict two-cycle. The person-level and aggregate-level objects differ, and changing sharing rules prevent inference of unitary household preferences.'}
bridge={'title':'An optional aggregation theorem','formula':'alignment','formulaTop':185,'formulaHeight':105,'secondFormula':'aggregate_cert','secondFormulaTop':340,'secondFormulaHeight':110,'caption':'Positive fixed α weights align the two certificate multipliers','notes':'Assume alphaA,alphaB>0 and positive mu_t with alphaA*lamA_t=alphaB*lamB_t=mu_t. Multiply the two member Afriat inequalities by alphaA and alphaB and add. Set q_t=xA_t+xB_t and V_t=alphaA*UA_t+alphaB*UB_t. The displayed aggregate Afriat certificate follows, hence aggregate GARP. This is a sufficient bridge, not a characterization of all economically constant-weight collective models. Novelty is unclaimed; it is an additional formalization exercise.'}
literature={'title':'What is already known','items':['Cherchye, De Rock, and Vermeulen (2007) give collective revealed preference characterizations.','Their collective Afriat theorem (2010) uses CARP for aggregate observations.','Today we formalize a transparent observed split special case.','A new economic result requires a separate novelty check and a sharper extension.'],'caption':'Econometrica 75, 553–574     Journal of Economic Theory 145, 1142–1163','notes':'Sources: https://doi.org/10.1111/j.1468-0262.2006.00757.x ; https://doi.org/10.1016/j.jet.2009.11.001 ; https://www.iza.org/publications/dp/3794/an-afriat-theorem-for-the-collective-model-of-household-consumption . Do not conflate the2010 JET paper with the separate2009 JPE Opening the Black Box paper. CARP incorporates transitive member relations, not ordinary aggregate GARP.'}
lab={'title':'The in class research lab','items':['Draw the two member affordability graphs and the aggregate two-cycle.','Prove that household Pareto efficiency implies each member’s GARP.','Combine that direction with the envelope result to obtain the equivalence.','Check the counterexample and document the scope of the theorem.'],'caption':'Core task: necessity and characterization     Extension: multiplier alignment','notes':'Suggested pace:15minutes on paper,45minutes formalizing,15minutes reviewing. The public starter supplies envelope facts. The completed file must contain actual theorems, not just commented statements. Instructors have separately compiled the solution. Students may attempt the aggregation bridge as an extension.'}
prompt=slides[19]
prompt['text']='Read the workshop README and CollectiveStarter.lean. Explain the observed split household model and the claimed GARP equivalence.\n\nProve one direction at a time. For necessity, hold the other member’s bundle fixed and reuse ordinary Afriat. For sufficiency, use the supplied support lemmas.\n\nPreserve every hypothesis and the conclusion. Compile after each change. Do not use sorry, admit, or new axioms. Explain what the checker verified.'
push=slides[20]
push['items'][1]='Run the setup checks, then the separate completed submission check.'
push['notes']+=' The README documents a startup check and a stronger submission check requiring completed declarations. A green starter build alone does not establish exercise completion.'
last=slides[21]
last['caption']='Ordinary aggregate GARP is stronger than the collective criterion'
last['items'][1]='Why household Pareto efficiency implies member GARP.'
last['items'][2]='Why the aggregate two-cycle is compatible with individual GARP.'
last['items'][3]='Which hypotheses and proof declarations the checker verified.'
slides=slides[:12]+[literature,model,theorem,necessity]+slides[13:17]+[data,aggregate,bridge,lab,prompt,push,last]
(ROOT/'content.json').write_text(json.dumps(slides,ensure_ascii=False,indent=2)+'\n')
print('Final deck:',len(slides)+1,'slides including cover')
