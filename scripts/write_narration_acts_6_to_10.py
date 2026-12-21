#!/usr/bin/env python3
"""Writes verbatim spoken English narration scripts for Acts VI through X (15 parts, ~4,100 words)."""

import os

NARR_DIR = "/Users/hoangminhduc/Downloads/Youtube/projects/02-forever-chemicals/narration"
os.makedirs(NARR_DIR, exist_ok=True)

SCRIPTS_6_TO_10 = {
    "act06_p1": """In October of nineteen ninety-eight, on the upper floors of a polished downtown tower in Cincinnati, Ohio, thirty-three-year-old attorney Robert Bilott was celebrating a milestone career achievement. After eight years of grueling eighty-hour weeks, he had just been invited to become a partner at Taft, Stettinius and Hollister—one of the most prestigious corporate law firms in the American Midwest.

History could hardly have chosen a more unlikely revolutionary. Rob Bilott was not a crusading plaintiff's lawyer. He was a corporate environmental defense specialist. His entire job consisted of defending giant chemical manufacturers against regulatory fines, Superfund cleanup bills, and toxic tort lawsuits. He had even worked cooperatively alongside DuPont's own environmental lawyers.

Then his office phone rang. On the line was a gruff, furious cattle farmer from Parkersburg, West Virginia, who refused to take no for an answer until Bilott heard one familiar name: Alma White, Bilott's beloved grandmother, who had lived in Parkersburg for decades and had told her neighbor Wilbur Tennant that her grandson knew environmental law.

Out of pure family courtesy, Bilott agreed to let Wilbur and his wife Sandra drive three hours to Cincinnati in January nineteen ninety-nine. They arrived carrying cardboard boxes overflowing with blurry Polaroid snapshots, state agency brush-off letters, and homemade VHS videotapes.

That night, sitting in a darkened conference room at a corporate defense firm, Bilott pushed Wilbur's cassette into a VCR—and watched dying Hereford cows with blackened teeth foam at the mouth beside snowy banks of chemical suds, before watching an elderly rancher weep as he dissected bright green organs in the mud. Something inside the corporate lawyer broke open. With his managing partner's reluctant permission, Bilott took Wilbur Tennant's case.""",

    "act06_p2": """At first, Bilott assumed Dry Run Landfill was a straightforward local permitting mistake—maybe heavy metals, arsenic, or routine industrial solvents leaking through a cracked liner. When he filed a federal lawsuit in the summer of nineteen ninety-nine and requested routine landfill manifests from DuPont and the U.S. Environmental Protection Agency, almost everything on the lists looked completely ordinary.

Until Bilott's eyes caught a single passing footnote in a letter DuPont had sent to the EPA about Dry Run Landfill. Buried in a sentence was an unfamiliar code: C-Eight.

Bilott walked down to the firm's law library and searched every federal hazardous chemical registry, every Superfund toxicity table, and every Clean Water Act database. C-Eight wasn't listed anywhere. As a corporate defense insider, Bilott suddenly felt a cold chill of recognition. Under American chemical law, tens of thousands of pre-nineteen-seventy-six industrial compounds had been grandfathered in without public toxicity testing. If C-Eight was unregulated, the only records explaining what it did to living creatures wouldn't be at the EPA—they would be sitting inside DuPont's own private medical and toxicology archives.

Bilott went back to federal court and won a sweeping discovery order compelling DuPont to turn over every internal memo, lab notebook, and email ever written about C-Eight.

DuPont responded with a classic corporate defense tactic: bury the lone lawyer alive. Tractor-trailers unloaded box after unsorted box into Taft's Cincinnati offices—more than one hundred ten thousand pages of scrambled documents stretching back half a century.

Throughout the winter of two thousand, Bilott locked himself in a windowless room, crawling on hands and knees across a sea of yellowing paper to arrange every memo in strict chronological order.""",

    "act06_p3": """Page by page, a fifty-year shadow history materialized across Bilott's office carpet.

There was Dorothy Hood's nineteen sixty-one warning of enlarged rat livers. There were the nineteen seventy-eight Washington Works worker blood tests. There was the spring nineteen eighty-one table documenting Bucky Bailey and a second baby born with severe eye deformities—followed immediately by the cancellation of the pregnancy study. There were the nineteen eighty-four undercover plastic jugs of contaminated tap water from Lubeck and Little Hocking, and the Wilmington boardroom minutes deciding filtration was not economically attractive.

There was even a secret nineteen ninety-eight primate experiment commissioned after Three M scientist Kris Hansen's blood-bank alarm: rhesus monkeys fed C-Eight sickened and died—including monkeys given the absolute lowest dose in the entire study, meaning scientists could not find any safe threshold of exposure at all. And near the top of the stack sat a panicked internal email sent by DuPont in-house attorney John Bowman in the year two thousand: the shit is about to hit the fan in West Virginia.

Even more shocking, when Three M finally bowed to Kris Hansen's Korean War blood data in May two thousand and announced it would stop manufacturing PFOS and C-Eight altogether, DuPont did not stop using C-Eight. Instead, DuPont built its own plant in Fayetteville, North Carolina, to keep making C-Eight itself.

Realizing seventy thousand men, women, and children along the Ohio River were drinking poisoned tap water that very morning without knowing it, Bilott stayed up drafting a nine-hundred-seventy-two-page public-interest letter backed by one hundred thirty-nine internal DuPont exhibits—and on March sixth, two thousand one, mailed it to the head of the U.S. EPA and the United States Attorney General.""",

    "act07_p1": """DuPont's retaliation was immediate and ferocious. Within weeks of Bilott's nine-hundred-seventy-two-page exposé landing in Washington, DuPont petitioned a West Virginia court for an emergency gag order to bar Robert Bilott from ever speaking to government regulators again, while threatening his law firm with sanctions. The federal judge read Bilott's exhibits—and threw DuPont's gag motion straight out of court.

In August two thousand one, Bilott filed a massive class-action lawsuit known as Leach versus E. I. du Pont on behalf of roughly seventy thousand residents across six contaminated water districts in West Virginia and Ohio—every household, school, and hospital whose drinking water contained at least zero point zero five parts per billion of C-Eight.

Yet Bilott immediately ran headfirst into one of the cruelest paradoxes in environmental law.

To win compensation for cancer or organ damage in an American courtroom, victims bear the burden of proving general and specific causation through peer-reviewed human epidemiological studies. Why didn't any large human epidemiological study on C-Eight exist in two thousand two? Because for fifty years, DuPont and Three M had kept C-Eight's presence in public drinking water a secret, ensuring independent university scientists didn't even know to look for it. By hiding the poison, DuPont had deprived its victims of the scientific proof needed to sue.

In September two thousand four, DuPont offered over seventy million dollars in class-action settlement funds—plus clean filtration plants for the six water districts—hoping residents would divide up a thousand dollars apiece and walk away forever.

Instead, Bilott proposed the boldest scientific gamble in the history of American litigation.""",

    "act07_p2": """Rather than pocketing small checks and letting DuPont off the hook, Bilott asked all seventy thousand plaintiffs to pool their settlement money into an unprecedented community medical experiment: the C-Eight Health Project.

Under the binding two-thousand-five agreement signed by DuPont, three world-renowned, completely independent epidemiologists—Doctor Tony Fletcher of the London School of Hygiene, Doctor Kyle Steenland of Emory University, and Doctor David Savitz of Brown University—were appointed as the C-Eight Science Panel. DuPont had to fund every dollar of their research, and both sides agreed in advance: for any disease where the panel found NO probable link to C-Eight, residents could never sue. For any disease where the panel DID confirm a probable link, DuPont waived the right to ever deny in court that C-Eight could cause that human illness.

Every resident in the six water districts was offered four hundred dollars to visit temporary trailers parked at local schools and fire halls, fill out an exhaustive medical history, and donate vials of blood.

The turnout stunned the scientific world. Sixty-nine thousand and thirty people—roughly eighty percent of the entire Mid-Ohio Valley population—rolled up their sleeves. In Little Hocking, Ohio, residents carried average blood C-Eight levels nearly sixty times higher than the national average. Meanwhile, in December two thousand five, the U.S. EPA fined DuPont sixteen point five million dollars for concealing decades of toxicity records—the largest civil administrative penalty in EPA history, yet less than forty-eight hours of DuPont's fluoropolymer revenue.

Then came the agonizing wait. Epidemiology on nearly seventy thousand human beings cannot be rushed. One year passed. Three years. Six years. Wilbur Tennant died of a heart attack in two thousand nine at age sixty-seven after battling cancer; his devoted wife Sandra died of cancer two years later, still waiting for science to speak.""",

    "act07_p3": """Finally, between late two thousand eleven and October two thousand twelve—seven years after sixty-nine thousand citizens gave their blood—the C-Eight Science Panel delivered its historic verdict.

After cross-referencing blood serum levels, residential water histories, and tens of thousands of verified hospital records, the scientists confirmed a probable link between PFOA exposure and six serious human diseases: kidney cancer, testicular cancer, ulcerative colitis, thyroid disease, pregnancy-induced hypertension and preeclampsia, and diagnosed high cholesterol.

Three thousand five hundred thirty-five sick and dying residents of the Ohio River Valley stepped forward to file individual personal-injury claims under the two-thousand-five pact.

And right at the finish line, DuPont pulled one final corporate maneuver. In two thousand fifteen, DuPont spun off its lucrative but liability-ridden fluorochemical division into a brand-new company named Chemours, prepared a mega-merger with Dow Chemical, and announced it would refuse any global settlement—forcing all three thousand five hundred thirty-five cancer survivors and widows to try their cases one by one in federal court. At four trials per year, DuPont's lawyers had calculated it would take eight hundred eighty-four years—long enough for every victim to die waiting.

Bilott took them straight to a federal jury in Columbus, Ohio. First came kidney cancer survivor Carla Bartlett: the jury awarded one point six million dollars. Next came testicular cancer survivor David Freeman: five point six million dollars, including punitive damages for malice. Third came Kenneth Vigneron: twelve point five million dollars, including ten point five million in punitive damages alone.

Staring down billions in punitive jury fury, DuPont and Chemours surrendered in February two thousand seventeen, paying six hundred seventy point seven million dollars to the families of Parkersburg.""",

    "act08_p1": """While juries in Ohio were finally holding DuPont accountable for C-Eight, biochemists in university laboratories were solving a deeper mystery—one that explains why forever chemicals are uniquely dangerous inside the human body compared to rats or mice.

When toxicologists tested PFOA on male laboratory rats back in the nineteen sixties and seventies, a male rat excreted half of the chemical from its body in just two to four days. That fast clearance allowed corporate toxicologists to argue for decades that trace parts per billion in water could never build up to dangerous levels.

Yet when the C-Eight Science Panel measured retired Parkersburg workers and residents years after water filters were installed, PFOA had a biological half-life in human beings of roughly two point three to three point eight years—and PFOS lingered with a half-life over five years! Why does a human body cling to an eight-carbon fluorochemical four hundred times longer than a rat?

The answer is a cruel masterpiece of molecular mimicry.

Classic persistent pollutants like D-D-T, P-C-Bs, and dioxins dissolve purely in fat, hiding quietly in adipose tissue. PFOA and PFOS are completely different. With an eight-carbon fluorinated tail and a negatively charged acid head, a molecule of C-Eight has almost the exact physical size, shape, and charge profile of caprylic acid—a natural eight-carbon dietary fatty acid that human cells rely on every day for energy and cell membranes.

Mistaking PFAS for vital fatty acids, our bloodstream welcomes them aboard human serum albumin—the most abundant transport protein in human plasma—ferrying them directly into the liver, thyroid, testes, and across the placental barrier into unborn children.""",

    "act08_p2": """Even worse is what happens inside your kidneys forty times every single day.

As blood surges through the millions of microscopic filters called glomeruli inside human kidneys, small unbound molecules of PFOA slip out of the blood and enter the raw pre-urine flowing down the proximal renal tubules. If nature simply let that fluid reach the bladder, humans would flush PFAS out of our bodies in a matter of days, just like male rats do.

Instead, lining the inner wall of human kidney tubules sits a specialized protein pump called Organic Anion Transporter Four—known to physiologists as O-A-T-Four. Evolution designed transporters like OAT-Four to rescue valuable nutrients, uric acid, and natural fatty acids from escaping in urine.

When OAT-Four encounters a molecule of PFOA drifting past in pre-urine, it mistakes the synthetic fluorochemical for a precious natural organic acid—grabs it, and actively pumps it right back out of your urine and back into your bloodstream!

Combined with a second recycling loop in the liver—where PFAS excreted into bile are reabsorbed all over again by the small intestine—our own organs trap us inside a closed biological recirculation loop. Every sip of contaminated water adds to a reservoir that takes decades to drain.

And once manufacturers realized regulators were finally closing in on eight-carbon PFOA and PFOS under the EPA's two-thousand-sixteen phase-out, the chemical industry exploited a fatal loophole in global law—turning one monster molecule into fifteen thousand.""",

    "act08_p3": """Under American chemical regulations, restrictions almost always target one exact molecular formula at a time. Ban an eight-carbon chain, and nothing stopped chemists from snipping off two carbons to make a six-carbon chain, or four carbons to make P-F-B-S, or inserting a single oxygen atom in the middle of the fluorinated spine to create a brand-new patented molecule. Environmental scientists have a name for this corporate shell game: regrettable substitution.

DuPont and its spin-off Chemours unveiled their flagship C-Eight replacement in two thousand nine under a sleek, reassuring brand name: Gen-X. Company brochures assured regulators that Gen-X cleared animal bodies faster and would be manufactured inside closed-loop recycling systems.

Then, in two thousand sixteen and seventeen, environmental engineer Detlef Knappe at North Carolina State University and investigative reporters at the Wilmington StarNews tested the Cape Fear River downstream of Chemours' Fayetteville Works plant in North Carolina.

For thirty-seven years—stretching all the way back to nineteen eighty—the Fayetteville factory had been quietly discharging Gen-X and dozens of unregulated fluoroether byproducts straight into the Cape Fear River, the drinking-water lifeline for two hundred fifty thousand people around Wilmington. Because shorter-chain replacements like Gen-X are even more water-soluble than C-Eight, Wilmington's conventional municipal treatment plants couldn't filter out a single drop.

Zoom out today, and the Organization for Economic Cooperation and Development counts between twelve thousand and fifteen thousand distinct PFAS compounds woven across two hundred industries: grease-proof fast-food wrappers, microwave popcorn bags, stain-proof carpets, waterproof hiking jackets, long-wear waterproof mascara, dental floss, semiconductor wafers, and even treated municipal sewage sludge spread as cheap biosolid fertilizer across millions of acres of cropland—poisoning family dairy farms from Maine to Michigan.""",

    "act09_p1": """In August of two thousand twenty-two, a team of atmospheric chemists led by Professor Ian Cousins at Stockholm University and E-T-H Zurich published a paper in Environmental Science and Technology that forced humanity to confront what we had actually done to the Earth.

For over a decade, Cousins and his team had collected rainwater, snow, and atmospheric aerosol samples from some of the most remote, uninhabited corners of the planet—from high-altitude weather stations on the Tibetan Plateau to pristine ice sheets across Antarctica.

What they discovered defied old assumptions that heavy industrial pollutants stay near cities. Because PFAS are powerful surfactants, they concentrate densely inside the microscopic surface film of the world's oceans. Every time an ocean wave crashes and bursts bubbles into the wind, sea-spray aerosols launch trillions of PFAS molecules high into the troposphere, where winds carry them across continents before clouds drop them back down as rain and snow.

When Cousins compared actual PFOA concentrations measured in global rainfall against the newest health-based safety advisories from the United States EPA and European regulators, the conclusion was stark: rainwater everywhere on planet Earth—even rain falling on Antarctica—is now judged unsafe for human beings to drink over a lifetime.

In the formal framework of Earth-system science, humanity had officially stepped outside the safe operating space of a planetary boundary for novel synthetic entities—saturating the global water cycle with indestructible molecules faster than geology can ever bury them.""",

    "act09_p2": """When something contaminates the rain on every continent and the blood of every child, someone eventually has to pay the bill. And in May of two thousand twenty-three, the Swedish non-profit International Chemical Secretariat, known as ChemSec, sat down with economists to calculate the most lopsided balance sheet in the history of industrial capitalism.

First, they added up the combined annual profits earned from PFAS production by the world's twelve largest fluorochemical manufacturers—including Three M, Chemours, Solvay, Daikin, and Arkema. Across the entire planet, all twelve corporations together cleared roughly four billion dollars a year in profit from forever chemicals.

Next, economists tallied the externalized annual cost paid by the rest of human society: cancer treatments, thyroid and fertility healthcare, contaminated farmland buyouts, military base groundwater remediation, and municipal drinking-water upgrades.

The global societal cost came to seventeen point five trillion dollars every single year.

Pause for a second to absorb that ratio. For every one dollar of private profit pocketed by PFAS manufacturers, the global public inherits more than four thousand three hundred seventy-five dollars in medical and environmental damage. Across Europe alone, the Forever Pollution Project mapped more than twenty-three thousand contaminated PFAS sites, costing European healthcare and water budgets fifty-two to eighty-four billion euros annually. It wasn't profitable chemistry; it was trillions of dollars of public debt disguised as cheap non-stick convenience.""",

    "act09_p3": """Between two thousand twenty-three and two thousand twenty-six, the legal and regulatory dam that Rob Bilott first cracked open in Parkersburg finally burst worldwide.

In June two thousand twenty-three, facing thousands of lawsuits from American mayors and water utilities whose wells were laced with firefighting foam and industrial runoff, DuPont, Chemours, and corporate sibling Corteva agreed to pay one point one eight five billion dollars into a municipal drinking-water cleanup fund. Weeks later, Three M agreed to pay between ten point three and twelve point five billion dollars over thirteen years to American public water suppliers—and announced that Three M would permanently exit all PFAS manufacturing globally by the end of two thousand twenty-five.

Across the Atlantic, five European nations—Germany, the Netherlands, Denmark, Norway, and Sweden—submitted the most sweeping chemical restriction proposal in human history to the European Chemicals Agency, moving to restrict more than ten thousand PFAS simultaneously as an entire chemical class, shutting the door on regrettable substitution once and for all.

And on April tenth, two thousand twenty-four, the United States Environmental Protection Agency enacted the first legally enforceable national drinking-water limits for forever chemicals in American history. For both PFOA and PFOS, the EPA set the Maximum Contaminant Level Goal—the true health-based safe level—at zero. And it set the enforceable tap-water ceiling at just four point zero parts per trillion.

Four parts per trillion is equivalent to four single drops of water dissolved across twenty Olympic-sized swimming pools—two hundred fifty times stricter than the secret one-part-per-billion memo DuPont buried in nineteen eighty-four. Over one hundred million Americans suddenly learned their local water utilities must now filter forever out of the tap.""",

    "act10_p1": """Which brings this eighty-five-year detective story directly to your kitchen sink, and to the blood flowing through your own veins right now. If carbon-fluorine bonds cannot be digested by any enzyme in your body, is there any proven way to get PFAS out of human blood—or out of our drinking water?

In April of two thousand twenty-two, hematologist Doctor Robin Gasiorowski and researchers at Macquarie University in Australia published the world's first randomized clinical trial on clearing PFAS from living human beings, in JAMA Network Open.

They recruited two hundred eighty-five Australian firefighters whose years of training with A-Triple-F foam had left elevated PFOS and PFHxS locked in their bloodstreams, and randomly divided them into three groups for twelve months: a control group, a group donating whole blood every twelve weeks, and a group donating blood plasma every six weeks.

Because PFAS ride specifically on serum albumin proteins inside liquid blood plasma rather than red blood cells, the results were striking. Whole-blood donations lowered serum PFAS by roughly ten percent. Regular plasma donations dropped blood PFAS concentrations by nearly thirty percent in a single year!

Of course, donating PFAS-laden plasma raises a profound ethical catch: if that plasma goes into a hospital transfusion bag, you simply pass the chemical to a vulnerable patient unless the extracted plasma is safely discarded through therapeutic plasmapheresis. Meanwhile, clinical trials are also testing cholesterol-lowering bile-acid binders like cholestyramine and high-soluble-fiber diets to intercept PFAS in the gut before the small intestine can reabsorb them.""",

    "act10_p2": """At home, protecting what enters your body starts with knowing one counterintuitive rule of physics: never boil tap water hoping to remove PFAS. Boiling evaporates pure water steam while leaving every non-volatile PFAS molecule behind, actually concentrating the poison in the pot.

Instead, separating PFAS from drinking water relies on three proven engineering barriers. First is Granular Activated Carbon—vast porous beds of super-heated coconut-shell or coal carbon whose hydrophobic surfaces grab long-chain molecules like PFOA and PFOS, though smaller short-chain cousins like Gen-X and PFBS can slip through once carbon pores fill up. Second are specialized positively charged Ion-Exchange Resins that snap onto the negatively charged acid heads of PFAS like microscopic magnets. And third—the gold standard for both homes and cities—is high-pressure Reverse Osmosis, forcing water molecules through semi-permeable membranes tight enough to reject ninety-five to ninety-nine percent of virtually every PFAS molecule known.

Yet filtration alone has a dark secret. When a city strips PFAS out of a billion gallons of drinking water onto spent carbon canisters or concentrated reverse-osmosis brine, those forever molecules are not dead. Throw a saturated filter into an ordinary landfill, and rainwater carries the PFAS right back into the rivers. Burn them in an under-heated municipal incinerator, and incomplete combustion can rain toxic hydrogen fluoride gas and greenhouse fluorocarbons onto working-class neighborhoods downwind.

To truly end the crisis, chemists had to find an Achilles' heel inside organic chemistry's strongest fortress—and shatter the carbon-fluorine bond forever.""",

    "act10_p3": """On August eighteenth, two thousand twenty-two, doctoral chemist Brittany Trang and Professor William Dichtel at Northwestern University, working alongside quantum chemists at U-C-L-A, unveiled that exact Achilles' heel on the cover of the journal Science.

For decades, engineers assumed breaking PFOA required temperatures hotter than volcanic lava—over eleven hundred degrees Celsius. Trang and Dichtel noticed something everyone else had overlooked. While the fluorinated carbon tail of PFOA and Gen-X is virtually invincible, the water-loving carboxylic acid head group sitting at one end of the chain is vulnerable.

By warming PFOA to just eighty to one hundred twenty degrees Celsius—barely hotter than a simmering kettle—inside a common industrial solvent called dimethyl sulfoxide, or D-M-S-O, mixed with ordinary sodium hydroxide lye, they snapped the carboxylic acid head clean off the molecule. Once decapitated, the invincible fluorinated tail suddenly destabilized in a rapid domino cascade, shedding fluorine atom after fluorine atom until all that remained were harmless carbon formates and benign mineral fluoride ions—the exact safe inorganic salt found in rocks and toothpaste.

And for tough sulfonate cousins like PFOS that lack a carboxylic head, engineers are now scaling Supercritical Water Oxidation reactors—pressurizing contaminated sludge above three hundred seventy-four degrees Celsius and two hundred eighteen atmospheres, where water enters a surreal fourth state of matter that dissolves and obliterates ninety-nine point nine nine percent of every PFAS chain in seconds.

Think back, one last time, to that frozen nineteen-fifty vial of Korean War blood. Roy Plunkett wasn't trying to poison the rain on Antarctica when he sawed open a steel cylinder in nineteen thirty-eight. Chemistry gave us a bond stronger than anything nature built in four billion years. What turned a miracle molecule into a planetary wound wasn't science—it was forty years of locked filing cabinets along the Ohio River. We are the first humans in history born with synthetic carbon-fluorine chains already flowing through our veins—and the generation now proving that even forever does not get the final word."""
}


def main():
    total = 0
    for key in sorted(SCRIPTS_6_TO_10.keys()):
        text = SCRIPTS_6_TO_10[key].strip() + "\n"
        words = len(text.split())
        total += words
        path = os.path.join(NARR_DIR, key + ".txt")
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        print("Wrote %s.txt (%d words)" % (key, words))
    print("--- Total Acts VI-X words: %d ---" % total)


if __name__ == "__main__":
    main()
