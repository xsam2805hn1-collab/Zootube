#!/usr/bin/env python3
"""Writes verbatim spoken English narration scripts for Acts I through V (15 parts, ~4,100 words)."""

import os

NARR_DIR = "/Users/hoangminhduc/Downloads/Youtube/projects/02-forever-chemicals/narration"
os.makedirs(NARR_DIR, exist_ok=True)

SCRIPTS_1_TO_5 = {
    "act01_p1": """In the autumn of nineteen ninety-seven, a young analytical chemist at Three M named Kris Hansen was handed what sounded like a routine laboratory assignment. Using a newly installed liquid chromatography mass spectrometer at the company's environmental lab in Saint Paul, Minnesota, she was asked to measure trace levels of a synthetic eight-carbon fluorochemical inside human blood.

To calibrate an instrument that sensitive, every chemist begins with the same foundational step. You need a blank control sample. Human blood serum containing zero trace of the chemical you are hunting, so you know exactly what clean looks like on the screen.

Hansen ordered pooled human blood serum from a commercial biological supply house, injected a drop into the machine, and watched the readout. Right where the screen should have stayed flat, a sharp peak rose out of the baseline. Molecular weight four hundred ninety-nine. Perfluorooctanesulfonate, known inside Three M as P-F-O-S, the active backbone of Scotchgard fabric protector and military firefighting foam.

Assuming her laboratory glassware had been contaminated by air inside the Three M building, Hansen threw out the vials, scrubbed every pipette with pure solvents, and ran distilled water blanks. The water blanks came back completely clean. Only the human blood lit up.

Puzzled, she ordered fresh blood donations from Red Cross blood banks across six different American states. Big industrial cities. Quiet farming towns. Coastal communities. Mountain valleys. Every single vial produced the exact same synthetic spike.""",

    "act01_p2": """Now genuinely alarmed, Hansen and her colleagues widened the circle far beyond the United States. They tested blood banks from Europe and Asia. They tested rural clinics hundreds of miles from any chemical factory. Every modern human sample carried the molecule.

Then they turned to wildlife. Surely animals living at the ends of the Earth would give them a clean baseline. They tested bald eagles near the Great Lakes. Polar bears roaming the high Arctic pack ice. Albatross chicks hatched on tiny coral atolls in the middle of the Pacific Ocean, two thousand miles from the nearest smokestack. Every bird, every bear, every seal carried synthetic carbon-fluorine chains circulating through its veins.

Desperate to prove her spectrometer was not imagining things, Hansen tracked down a medical time capsule. Deep inside a government freezer sat a forgotten archive of blood serum drawn from young American soldiers entering basic training for the Korean War between nineteen forty-eight and nineteen fifty-one, just before fluorochemicals were mass-produced for consumers.

When Hansen injected that nineteen-fifty blood into the mass spectrometer, the line across her monitor stayed completely flat. Zero parts per billion.

For the first time, the meaning of her data came into terrifying focus. In less than fifty years, without a single public vote, warning label, or headline, human industry had permanently altered the chemical composition of ninety-nine percent of every human bloodstream on Earth.""",

    "act01_p3": """How does a man-made molecule escape a handful of factories and conquer the entire biosphere, from deep-sea whales to the umbilical cord blood of newborn babies?

The answer sits on the periodic table, at atomic number nine. Fluorine.

Fluorine is the most electronegative element in the universe, scoring three point nine eight on the Pauling scale. It pulls electrons toward itself more ferociously than any other atom in chemistry. When you bond fluorine directly to a chain of carbon atoms, fluorine draws electron density so tightly that the bond acquires partial ionic character, shrinking the distance between the two nuclei and locking them together like a magnetic vise.

To snap a standard carbon-carbon bond takes roughly three hundred forty-seven kilojoules per mole. A carbon-hydrogen bond takes four hundred thirteen. A single carbon-fluorine bond demands up to five hundred forty-four kilojoules per mole. It is the strongest single covalent bond in all of organic chemistry.

Even more remarkable, when you surround an eight-carbon backbone with fifteen or seventeen fluorine atoms, those larger fluorine spheres twist into a dense, negatively charged helical armor around the carbon spine. Water cannot dissolve that fluorinated tail. Oil cannot penetrate it. Fire cannot burn it. Ultraviolet sunlight cannot crack it. And across three point eight billion years of evolution on Earth, not one bacterium, fungus, or liver enzyme ever evolved the molecular machinery needed to digest a long perfluorinated carbon chain.

Once we forged these molecules, they were effectively immortal. And as tens of thousands of locked corporate pages would eventually reveal, the companies that made them knew what they were doing to living bodies forty years before the rest of us learned their name.""",

    "act02_p1": """The story of forever chemicals begins not with malice, but with a twenty-seven-year-old chemist, a block of dry ice, and a sawed-open steel cylinder on the morning of April sixth, nineteen thirty-eight.

At DuPont's Jackson Laboratory in Deepwater, New Jersey, young PhD chemist Roy Plunkett and his lab technician Jack Rebok were trying to invent a new, non-toxic refrigerant gas to compete in the booming household refrigerator market. Plunkett had manufactured about one hundred pounds of an obscure gas called tetrafluoroethylene—two carbon atoms double-bonded together, flanked by four fluorine atoms—and stored the pressurized cylinders overnight on dry ice at minus seventy-eight degrees Celsius.

That Wednesday morning, Rebok placed one cylinder on a cast-iron scale, connected it to a mixing chamber, and opened the brass valve. Nothing came out. Not even a whisper of hiss. Rebok tapped the pressure gauge; it read completely empty.

Yet when Plunkett looked down at the mechanical balance scale, the cylinder still weighed the exact same weight as when it had been filled with pressurized gas the night before. Somehow, the gas had vanished without leaving the bottle.

Unscrewing the valve entirely, Plunkett pushed a stiff metal wire down the neck of the cylinder and felt something solid inside. Ignoring standard laboratory safety rules for pressurized vessels, he and Rebok carried the heavy steel tank to a machine shop vise and hacksawed it clean in half.""",

    "act02_p2": """Packed along the inner steel walls of the cylinder was a chalk-white, waxy powder. Under intense pressure and cold, the iron lining of the tank had acted as an accidental catalyst, snapping open the double bonds of the gas molecules so they linked end-to-end into giant chains of hundreds of thousands of repeating carbon-fluorine units: polytetrafluoroethylene, or P-T-F-E.

Plunkett began testing the strange white solid against every brutal reagent in DuPont's laboratory. Concentrated sulfuric acid did nothing to it. Fuming nitric acid rolled right off. Boiling sodium hydroxide left it untouched. Soldering irons could not melt it. And when rubbed between two fingers, its coefficient of static friction was lower than wet ice sliding across wet ice. Practically nothing on Earth could stick to it, and nothing on Earth could destroy it.

Still, DuPont executives initially shelved the discovery. Synthesizing fluorine polymers in nineteen thirty-nine was wildly expensive and dangerously explosive, with no obvious consumer market worth the cost.

Then, three years later, World War Two collided with nuclear physics.

In nineteen forty-two, engineers leading the classified Manhattan Project faced a crisis that threatened to halt the American atomic bomb program before it even began. Natural uranium ore contains less than one percent fissile Uranium-two-thirty-five; the other ninety-nine point three percent is heavier Uranium-two-thirty-eight. Because both isotopes behave identically in chemical reactions, the only scalable way to separate them was by exploiting their tiny difference in mass as a gas.""",

    "act02_p3": """To turn solid uranium metal into a gas at moderate temperatures, Manhattan Project chemists reacted it with elemental fluorine to create uranium hexafluoride. There was just one terrifying problem. Uranium hexafluoride is one of the most viciously corrosive substances known to science. The moment it touched ordinary rubber gaskets, leather valves, metal pipe joints, or hydrocarbon lubricating grease inside high-speed gas pumps, it chewed right through the seals or triggered violent chemical explosions.

Inside Oak Ridge, Tennessee, the U.S. Army Corps of Engineers was building the K-Twenty-Five Gaseous Diffusion Plant—a mammoth U-shaped fortress stretching half a mile long, covering forty-four acres under a single roof, packed with thousands of miles of vacuum piping and porous nickel barriers. Without corrosion-proof gaskets and valve packings, K-Twenty-Five could never hold pressure.

Word reached General Leslie Groves that DuPont possessed a secret fluoropolymer that even elemental fluorine could not attack, because every carbon bond on its surface was already saturated with fluorine. Under wartime secrecy, the military requisitioned DuPont's entire output under the classified code name Joe's Stuff. Coated onto thousands of Oak Ridge seals and valves, PTFE held back uranium hexafluoride day and night, enabling the enrichment of uranium for the Hiroshima bomb.

DuPont registered the civilian trademark Teflon in nineteen forty-five. Meanwhile, six hundred miles west in Saint Paul, Minnesota, a corporation called Three M had just licensed a radical new process from Penn State chemist Joseph Simons called electrochemical fluorination—allowing Three M to mass-produce water-soluble eight-carbon cousins of Teflon that were about to enter every home and waterway in America.""",

    "act03_p1": """When peace returned after nineteen forty-five, DuPont saw gold in Teflon. In nineteen fifty-one, the company launched commercial fluoropolymer manufacturing at its sprawling Washington Works complex on the banks of the Ohio River, seven miles southwest of Parkersburg, West Virginia.

To manufacture fine Teflon dispersions cleanly, DuPont engineers couldn't just polymerize tetrafluoroethylene gas in dry tanks—the reaction released tremendous heat and risked runaway explosions. Instead, they needed to suspend microscopic droplets of the growing polymer inside agitated vats of water. And because PTFE violently repels water, they needed a special synthetic soap—a surfactant whose tail was coated in fluorine so it could hug the Teflon particles, while its electrically charged head dissolved smoothly in water.

DuPont bought barrels of that exact synthetic soap from Three M. Its formal chemical name was ammonium perfluorooctanoate. Inside the factory gates of Parkersburg, engineers gave its eight-carbon chain a brisk industrial shorthand: C-Eight.

Even in nineteen fifty-one, Three M sent handling guidance warning DuPont that liquid C-Eight waste should be incinerated or shipped to specialized chemical reclamation facilities—never flushed untreated into surface rivers.

Out in the public eye, however, fluorochemistry looked like pure mid-century magic. In nineteen fifty-four in Paris, French engineer Marc Gregoire tried using Teflon to keep his fishing reel from tangling. Watching him in the kitchen, his wife Colette asked a question that changed domestic history: if nothing sticks to that coating, why don't you put it on my aluminum frying pans? Two years later they founded Tefal, selling over a million non-stick skillets a year across Europe before Marion Trozzolo brought the Happy Pan to joyful American department stores in nineteen sixty-one.""",

    "act03_p2": """At almost the exact same moment in Minnesota, Three M chemist Patsy Sherman noticed that an accidental splash of fluorochemical latex on a lab assistant's white canvas tennis shoe refused to stain—repelling coffee, oil, soap, and solvent alike. By nineteen fifty-six, Three M had turned PFOS chemistry into Scotchgard, coating millions of living-room sofas, carpets, raincoats, and paper food boxes.

Better Things for Better Living Through Chemistry, DuPont's famous slogan promised. Yet behind the closed doors of corporate toxicology labs, alarm bells were already ringing.

As early as nineteen fifty, internal Three M mouse tests noted that perfluorinated compounds lingered strangely in animal blood. In nineteen fifty-six, researchers at Stanford University proved these chemicals bound directly to proteins in human blood plasma.

Then came nineteen sixty-one at DuPont's own Haskell Laboratory for Toxicology and Industrial Medicine in Delaware. DuPont's Chief of Toxicology, Dorothy Hood, tested C-Eight on rats and rabbits and discovered dramatic liver enlargement even at low exposure doses. She authored an internal warning memo stating plainly that C-Eight materials were toxic and must be handled with extreme care.

Inside Washington Works, machinists and line workers were also stumbling into the plant infirmary with mysterious forty-degree Celsius fevers, violent shivering chills, and crushing chest tightness—a syndrome factory workers dubbed the Teflon shakes, and doctors called polymer fume fever. When DuPont tested heated PTFE in animal chambers and laced cigarettes with microscopic grains of Teflon dust, they saw that heating PTFE past two hundred sixty to three hundred degrees Celsius released lethal ultrafine fluoropolymer fumes capable of killing laboratory birds in minutes. None of this slowed expansion.""",

    "act03_p3": """Then, on July twenty-ninth, nineteen sixty-seven, a military catastrophe off the coast of Vietnam supercharged the spread of forever chemicals across the globe.

Aboard the nuclear-capable supercarrier U.S.S. Forrestal in the Gulf of Tonkin, an electrical power surge accidentally fired an underwing Zuni rocket across a crowded flight deck packed with fully fueled attack jets. Within seconds, ruptured fuel tanks erupted into a raging inferno that cooked off thousand-pound bombs, tore holes through the armored deck, and killed one hundred thirty-four American sailors.

Traumatized by how fast burning jet fuel overwhelmed conventional water and protein foams, the United States Naval Research Laboratory accelerated deployment of a breakthrough developed alongside Three M: Aqueous Film-Forming Foam, or A-Triple-F.

Powered by PFOS and related perfluorinated surfactants, A-Triple-F worked like liquid armor. When sprayed onto blazing aviation fuel, the fluorinated molecules raced across the surface of the burning hydrocarbon to form a microscopic, vapor-sealing blanket that suffocated roaring jet fires in under thirty seconds.

It saved countless pilots' lives. Soon, the Department of Defense and Federal Aviation Administration mandated fluorochemical A-Triple-F across hundreds of military airbases, naval shipyards, municipal fire academies, and civilian airports worldwide.

Nobody told the firefighters who trained knee-deep in white foam every week—watching millions of gallons wash off concrete tarmacs straight into storm drains and sandy soil—that every drop of that miracle foam would percolate unchanged into the drinking-water aquifers of surrounding towns for centuries to come.""",

    "act04_p1": """By the mid-nineteen seventies, the invisible tide had reached the bloodstream of ordinary citizens—and a single phone call nearly blew the secret wide open twenty-five years early.

In nineteen seventy-five, two independent academic researchers, Doctor Donald Taves at the University of Rochester and dental researcher Warren Guy, were studying how cavity-preventing inorganic fluoride moved through blood. Using nuclear magnetic resonance, they noticed something baffling in pooled blood purchased from five different American blood banks. Alongside ordinary mineral fluoride sat a second, unidentified form of fluorine covalently bound to organic carbon.

Guy and Taves reasoned that synthetic organic fluorine had to come from industrial consumer products like Scotchgard. So they picked up the telephone, called Three M, and innocently asked the company's scientists whether Three M had any idea what this mystery organic fluorine in American blood banks might be.

Three M scientists pleaded complete ignorance and hung up.

Privately, Three M launched an urgent, confidential investigation. In nineteen seventy-six, Three M's own lab tested public blood bank samples, confirmed the mystery chemical in Americans' veins was indeed Three M's own PFOS and PFOA, and tested workers at Three M's Chemolite plant—finding organic fluorine levels up to one thousand times higher than the general public. Three M never called Taves and Guy back. When the researchers published their paper speculating gently about industrial sources, Three M stayed silent.

And when Congress passed the Toxic Substances Control Act of nineteen seventy-six—whose Section Eight-E legally required chemical manufacturers to immediately notify the Environmental Protection Agency of any evidence of substantial risk to human health—both Three M and DuPont kept their blood files locked tight.""",

    "act04_p2": """In nineteen seventy-eight, DuPont's Medical Director Bruce Karrh quietly reviewed blood tests from workers at the Washington Works plant near Parkersburg and confirmed C-Eight was accumulating heavily in DuPont employees' blood, accompanied by abnormal liver enzyme readings. A year later, DuPont compiled a secret internal review of C-Eight animal studies showing liver damage in dogs and one hundred percent mortality in monkeys at elevated doses. Again, nothing was reported to the EPA or to the men and women clocking into the plant.

Then came March of nineteen eighty-one.

Three M urgently notified DuPont of a deeply disturbing new rat teratology study: pregnant rats exposed to C-Eight gave birth to pups with severe congenital eye defects. Because C-Eight crossed the mammalian placenta in rats, DuPont medical officers quietly pulled pregnancy records for eight women who had recently worked inside the Teflon division at Washington Works while pregnant.

One of those workers was a young mother named Sue Bailey. During her first trimester in nineteen eighty, Sue had worked around bubbling vats and overflowing slurry pipes of C-Eight. On January sixteenth, nineteen eighty-one, she gave birth to a baby boy named William, nicknamed Bucky.

Little Bucky Bailey entered the world with only one nostril, a jagged, serrated eyelid, and a deformed keyhole-shaped pupil and tear duct that doctors had never seen before—requiring dozens of painful reconstructive surgeries throughout his childhood to save his face and vision.

Out of just seven recorded births among those Teflon-line mothers, two babies—nearly thirty percent—were born with severe eye and tear-duct deformities matching Three M's rat study.""",

    "act04_p3": """Faced with human babies born with the exact birth defects predicted by laboratory rat tests, DuPont made a chilling series of decisions in the spring of nineteen eighty-one.

In April, management abruptly removed all female employees capable of bearing children from C-Eight work areas. When Sue Bailey asked a company doctor whether her son's facial deformities could be connected to the chemicals she had breathed on the Teflon line, she was told no evidence linked her job to Bucky's condition. DuPont then quietly shut down its employee pregnancy tracking study before more births were logged, omitted the human birth defects from reports shared back with Three M, and hid the entire file from federal regulators.

Three years later, in nineteen eighty-four, DuPont engineers began worrying that C-Eight dust billowing from tall smokestacks and seeping out of unlined earthen digestion ponds was migrating off company property into public drinking water. DuPont dispatched technicians in plain civilian clothes across the Ohio River into Little Hocking, Ohio, and down the highway into Lubeck, West Virginia, asking local gas stations and country stores if they could fill plastic jugs from the tap.

Back in the lab, those public drinking-water taps tested between one point five and three point five five parts per billion of C-Eight—more than triple DuPont's own secret internal safety limit of one part per billion.

On May twenty-second, nineteen eighty-four, senior executives, lawyers, and toxicologists gathered at DuPont headquarters in Wilmington, Delaware. Installing scrubbers or switching chemicals was deemed, in the written meeting minutes, not economically attractive. Teflon was earning over a hundred million dollars a year. So DuPont told the towns nothing—and doubled production, dumping more than seven thousand tons of C-Eight waste into the Ohio River, unlined pits, and a wooded ravine upstream of a cattle farmer named Wilbur Tennant.""",

    "act05_p1": """If you drove five miles out of Parkersburg in the nineteen eighties, up winding country roads flanked by white oak and hickory trees, you reached the rolling green pastures of Dry Run Creek. That valley was home to Wilbur Earl Tennant and his brothers—fourth-generation West Virginia outdoorsmen who had built a proud cattle farm from scratch with calloused hands, raising gentle, white-faced Hereford beef cows.

In the early nineteen eighties, land agents from DuPont knocked on Wilbur's door offering to buy a secluded hollow upstream of his pasture. Wilbur flatly refused. He didn't trust chemical landfills near running water.

His younger brother Jim Tennant, however, worked as a laborer inside DuPont's Washington Works plant, was battling severe chronic illness, and desperately needed medical money for his family. DuPont executives assured Jim and state permit officers that the sixty-six-acre ravine would only ever serve as a non-hazardous landfill for harmless factory construction rubble, scrap metal, and office trash. Reluctantly, Jim sold the sixty-six acres.

DuPont named the site Dry Run Landfill and opened its gates in nineteen eighty-four. Almost immediately, tank trucks began rolling up the hill from Washington Works—not just with broken concrete, but with seven thousand one hundred tons of concentrated, C-Eight-soaked chemical sludge. Bulldozers buried the toxic cake straight into dirt trenches above an underground drainage pipe that emptied directly into Dry Run Creek—the exact clear stream where Wilbur Tennant's cattle drank every afternoon.""",

    "act05_p2": """At first, the changes along Dry Run Creek were subtle. A strange chemical odor hung in the damp morning fog. Banks of thick, soapy white foam two feet high piled up behind fallen logs after every rainstorm, refusing to pop or wash away.

Soon, Wilbur noticed the silence in the woods. No minnows darted in the shallows. Dead frogs, dead rabbits, and dead white-tailed deer began turning up stiff along the muddy creek banks with blood oozing from their noses.

Then the horror struck his Hereford herd.

Despite lush knee-high pasture grass and clean hay bales, Wilbur's cows began dropping weight until their ribs jutted through patchy, falling hair. Calves were born dead in the spring mud with grotesque swollen heads and cloudy, deformed blue eyes eerily reminiscent of the nineteen eighty-one birth-defect files sitting ten miles away in DuPont's locked cabinets. Grown cows developed massive external tumors, chronic black diarrhea, and teeth that turned pitch-black and crumbled down to the gums from severe fluoride toxicity.

Most terrifying of all to a lifelong cattleman, gentle cows that Wilbur had hand-fed since birth suddenly lost their minds and eyesight, charging blindly through barbed-wire fences to ram his pickup truck before collapsing dead in the creek bed. One after another, Wilbur dragged one hundred fifty-three dead cows—and eventually nearly two hundred eighty animals—into burial trenches across his farm.""",

    "act05_p3": """Wilbur Tennant tried every official door an American citizen is taught to trust. He called local veterinarians across Wood County. The moment they heard the word DuPont, they refused to drive out to his farm or declined to write down autopsy findings.

Parkersburg was the quintessential company town. DuPont employed thousands of breadwinners at the highest wages in West Virginia. DuPont built the hospital wings, endowed the high school stadium, sponsored the youth leagues, and dined with state judges and governors. Going against DuPont in Parkersburg meant social and professional suicide.

Left completely alone, Wilbur drove into town and bought a bulky nineteen-nineties VHS camcorder. Out in the freezing mud of his pasture, with hands shaking from grief and fury, the sixty-year-old rancher took a butcher knife, cut open his own dead cows on camera, and zoomed the lens onto emerald-green gallbladders, blackened livers, and strange fibrous lesions, narrating directly onto magnetic tape: look what DuPont is doing to my cattle; a working man hasn't got a chance in West Virginia.

When Wilbur finally forced a meeting with the West Virginia Department of Environmental Protection, state officials partnered with DuPont to appoint a review panel of six veterinarians—half chosen by DuPont, half by regulators. Without ever testing Dry Run Landfill for C-Eight, the panel issued an official report blaming Wilbur Tennant himself—accusing a lifelong cattleman of starving his own herd through poor nutrition, bad husbandry, and worms.

Humiliated, broke, and already coughing from the cancer growing inside his own chest, Wilbur had just one card left: a neighbor named Alma White, whose grandson happened to be an environmental lawyer across the border in Cincinnati."""
}


def main():
    total = 0
    for key in sorted(SCRIPTS_1_TO_5.keys()):
        text = SCRIPTS_1_TO_5[key].strip() + "\n"
        words = len(text.split())
        total += words
        path = os.path.join(NARR_DIR, key + ".txt")
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        print("Wrote %s.txt (%d words)" % (key, words))
    print("--- Total Acts I-V words: %d ---" % total)


if __name__ == "__main__":
    main()
