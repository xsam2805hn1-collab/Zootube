import AVFoundation
import AppKit
import CoreGraphics
import CoreImage
import Foundation

// ============================================================================
// Ultra-Fast Pre-Cached Per-Act 1080p Bienac Documentary Renderer
// Usage: render_act_bienac_1080p <act_number 1..10>
// Reads exact timestamps from narration/timings.json and renders
// build/act01.mp4 .. build/act10.mp4 at 1920x1080 @ 30fps H.264 High Profile.
// ============================================================================

guard CommandLine.arguments.count >= 2, let targetAct = Int(CommandLine.arguments[1]), (1...10).contains(targetAct) else {
    fatalError("Usage: render_act_bienac_1080p <act_number 1..10>")
}

let W = 1920
let H = 1080
let FPS: Int32 = 30

let baseDir = "/Users/hoangminhduc/Downloads/Youtube"
let projDir = "\(baseDir)/projects/02-forever-chemicals"
let imgDir = "\(projDir)/assets/images"
let vidDir = "\(projDir)/assets/videos"
let timingsPath = "\(projDir)/narration/timings.json"
let buildDir = "\(projDir)/build"
try? FileManager.default.createDirectory(atPath: buildDir, withIntermediateDirectories: true)

let outPath = String(format: "%@/act%02d.mp4", buildDir, targetAct)

struct ChunkTiming: Decodable {
    let index: Int
    let id: String
    let act: Int
    let part: Int
    let speech_start_sec: Double
    let speech_duration_sec: Double
    let speech_end_sec: Double
    let visual_start_sec: Double
    let visual_end_sec: Double
}

struct TimingsPayload: Decodable {
    let total_duration_sec: Double
    let chunks: [ChunkTiming]
}

enum VisualModule {
    case chromatogram(title: String, peakLabel: String, subLabel: String)
    case serumBars(rows: [(String, String, CGFloat, Bool)])
    case bondEnergy(showDecarb: Bool)
    case schematic(title: String, steps: [(String, String)])
    case thresholdCurve(title: String, thresholdLabel: String, items: [(String, CGFloat, Bool)])
    case memoCard(header: String, subject: String, line1A: String, line1B: String, line2A: String, line2B: String, footer: String)
    case riverMap(riverName: String, nodes: [(String, String)])
    case diseaseMatrix(showVerdicts: Bool)
    case kidneyLoop(showPlasmaTrial: Bool)
    case planetaryScale(showEPALimit: Bool)
}

struct CaptionBeat {
    let t1: String
    let t2: String
    let t3: String
    let gold: Bool
}

struct SegmentSpec {
    let chapterBanner: String
    let brollFile: String
    let brollOffset: Double
    let imgA: String
    let stampA: String
    let imgB: String
    let stampB: String
    let module: VisualModule
    let beats: [CaptionBeat]
}

// Colors
func cgColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    return CGColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}
func nsColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> NSColor {
    return NSColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}

let colIvory    = nsColor(242, 239, 233)
let colWarmGray = nsColor(184, 178, 166)
let colSlate    = nsColor(124, 152, 176)
let colGold     = nsColor(229, 201, 123)
let colCrimson  = nsColor(217, 83, 79)
let colFluorine = nsColor(74, 222, 128)

func smoothStep(_ e0: CGFloat, _ e1: CGFloat, _ x: CGFloat) -> CGFloat {
    if e1 <= e0 { return x >= e1 ? 1.0 : 0.0 }
    let t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3.0 - 2.0 * t)
}

// Complete 30-Segment Documentary Visual Choreography (act01_p1 .. act10_p3)
let SPECS: [String: SegmentSpec] = [
    "act01_p1": SegmentSpec(
        chapterBanner: "ACT I · THE MISSING CONTROL GROUP",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 65.0,
        imgA: "act01_01_blood_vials_lab", stampA: "3M ENVIRONMENTAL LAB // ST. PAUL, MINNESOTA (AUTUMN 1997)",
        imgB: "act07_01_epidemiology_blood_centrifuge", stampB: "U.S. RED CROSS POOLED SERUM // 6-STATE SCREENING",
        module: .chromatogram(title: "LC-MS Mass Spectrometry Blank Screening", peakLabel: "m/z = 499 · PFOS (C8 Sulfonate)", subLabel: "Every modern U.S. Red Cross blood bank tested positive"),
        beats: [
            CaptionBeat(t1: "Autumn 1997 · St. Paul, Minnesota", t2: "Kris Hansen & The Missing Blank Control", t3: "Liquid chromatography mass spectrometry screening of human serum", gold: true),
            CaptionBeat(t1: "Molecular Weight 499 · PFOS", t2: "Active Backbone of Scotchgard & Firefighting Foam", t3: "Distilled water blanks ran clean — only human blood spiked", gold: false),
            CaptionBeat(t1: "Six U.S. Red Cross Blood Banks", t2: "Industrial Cities, Farm Towns & Mountain Valleys", t3: "Every single pooled modern human serum vial carried PFOS", gold: true)
        ]
    ),
    "act01_p2": SegmentSpec(
        chapterBanner: "ACT I · THE 1950 KOREAN WAR VAULT",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 145.0,
        imgA: "act01_02_korean_war_medics_1950", stampA: "U.S. ARMY SIGNAL CORPS SC-348679 // KOREA · 19 SEP 1950",
        imgB: "act09_01_antarctica_tibetan_rain_ice", stampB: "ARCTIC & MID-PACIFIC WILDLIFE BIOACCUMULATION SURVEY",
        module: .serumBars(rows: [
            ("1948–1951 Korean War Recruit Serum", "0.0 ppb (Last Clean Human Baseline)", 0.02, false),
            ("Arctic Polar Bears & Pacific Albatross", "12.8 ppb PFOS Detected", 0.44, true),
            ("1997–2000 Modern Human Blood Banks", "29.4 ppb Mean PFOS (99% of Humanity)", 0.96, true)
        ]),
        beats: [
            CaptionBeat(t1: "No Clean Wildlife Left on Earth", t2: "Bald Eagles, Arctic Polar Bears & Mid-Pacific Albatrosses", t3: "Synthetic C–F chains found 2,000 miles from the nearest factory", gold: false),
            CaptionBeat(t1: "1948–1951 Korean War Serum Vault", t2: "Frozen Pre-Commercial U.S. Army Recruit Blood Archive", t3: "Mass spectrometer stayed flat: 0.0 parts per billion", gold: true),
            CaptionBeat(t1: "99% of Humanity Altered in 50 Years", t2: "Without a Single Public Vote or Warning Label", t3: "From deep-sea whales to newborn umbilical cord blood", gold: true)
        ]
    ),
    "act01_p3": SegmentSpec(
        chapterBanner: "ACT I · THE CARBON-FLUORINE FORTRESS",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 70.0,
        imgA: "act04_02_pfos_3d_structure", stampA: "PERFLUOROOCTANESULFONATE (C₈F₁₇SO₃⁻) // HELICAL FLUORINE SHEATH",
        imgB: "act01_03_pfoa_3d_molecule", stampB: "FLUORINE (ATOMIC NO. 9) // 3.98 PAULING ELECTRONEGATIVITY",
        module: .bondEnergy(showDecarb: false),
        beats: [
            CaptionBeat(t1: "Atomic Number 9 · Fluorine", t2: "3.98 Pauling Electronegativity — Universe's Electron Magnet", t3: "Partial ionic bond shrinks C–F length into an armored vise", gold: true),
            CaptionBeat(t1: "544 Kilojoules Per Mole", t2: "Strongest Single Covalent Bond in Organic Chemistry", t3: "Immune to water, oil, fire, UV light, and 3.8 billion years of enzymes", gold: false),
            CaptionBeat(t1: "Forever Chemicals: The 60-Year Cover-Up", t2: "15,000 Immortal Synthetic Molecules", t3: "Manufacturers knew the biological toll 40 years before the public", gold: true)
        ]
    ),
    "act02_p1": SegmentSpec(
        chapterBanner: "ACT II · APRIL 6, 1938: THE SAWED CYLINDER",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 130.0,
        imgA: "extra01_gas_cylinders_lab", stampA: "DUPONT JACKSON LABORATORY // DEEPWATER, NEW JERSEY (06 APR 1938)",
        imgB: "act02_01_dupont_experimental_station", stampB: "DR. ROY J. PLUNKETT & JACK REBOK // TFE REFRIGERANT TEST",
        module: .schematic(title: "April 6, 1938 · Spontaneous TFE Polymerization", steps: [
            ("1. Pressurized TFE Gas (C₂F₄)", "100 lbs stored overnight on dry ice (-78°C)"),
            ("2. Zero Valve Pressure", "Gauge read empty — yet cylinder weight was unchanged"),
            ("3. Hacksawed Steel Tank", "Iron wall catalyzed white waxy solid: PTFE")
        ]),
        beats: [
            CaptionBeat(t1: "April 6, 1938 · Deepwater, New Jersey", t2: "Dr. Roy Plunkett (27) & Technician Jack Rebok", t3: "Hunting a non-toxic refrigerant inside DuPont's Jackson Lab", gold: true),
            CaptionBeat(t1: "The Cylinder That Weighed Too Much", t2: "Zero Gas Pressure on the Gauge — Full Weight on the Scale", t3: "Sawing open the steel tank revealed a mysterious white powder", gold: false)
        ]
    ),
    "act02_p2": SegmentSpec(
        chapterBanner: "ACT II · POLYTETRAFLUOROETHYLENE (PTFE)",
        brollFile: "vid02_atomic_manhattan_project_oak_ridge.mp4", brollOffset: 55.0,
        imgA: "extra02_ptfe_chemical_structure", stampA: "U.S. PATENT NO. 2,230,654 // TETRAFLUOROETHYLENE POLYMERS (1941)",
        imgB: "act02_01_dupont_experimental_station", stampB: "DUPONT EXPERIMENTAL STATION // EXTREME ACID & HEAT TRIALS",
        module: .bondEnergy(showDecarb: false),
        beats: [
            CaptionBeat(t1: "Slicker Than Wet Ice on Wet Ice", t2: "Polytetrafluoroethylene — (CF₂–CF₂)ₙ Giant Polymer", t3: "Unscathed by fuming nitric acid, sulfuric acid, or soldering irons", gold: false),
            CaptionBeat(t1: "1942 · The Uranium Enrichment Crisis", t2: "Separating 0.7% Fissile U-235 from 99.3% U-238", t3: "World War II collided with Plunkett's shelved curiosity", gold: true)
        ]
    ),
    "act02_p3": SegmentSpec(
        chapterBanner: "ACT II · MANHATTAN PROJECT: OAK RIDGE K-25",
        brollFile: "vid02_atomic_manhattan_project_oak_ridge.mp4", brollOffset: 115.0,
        imgA: "act02_02_oak_ridge_k25_aerial", stampA: "MANHATTAN PROJECT // K-25 GASEOUS DIFFUSION PLANT (44 ACRES)",
        imgB: "act02_03_oak_ridge_workers_1945", stampB: "OAK RIDGE OPERATIONS // CLASSIFIED CODE NAME: 'JOE'S STUFF'",
        module: .schematic(title: "Oak Ridge K-25 · Uranium Hexafluoride (UF₆) Seals", steps: [
            ("Corrosive UF₆ Gas Crisis", "Destroyed conventional metal valves & exploded hydrocarbon grease"),
            ("Code Name 'Joe's Stuff'", "Saturated PTFE gaskets held vacuum across miles of K-25 pipes"),
            ("1945–1947 Post-War Dual Birth", "DuPont trademarks TEFLON · 3M licenses Simons' ECF (C8 & PFOS)")
        ]),
        beats: [
            CaptionBeat(t1: "Oak Ridge K-25 · 44 Acres Under One Roof", t2: "Containing Viciously Corrosive Uranium Hexafluoride (UF₆)", t3: "Classified military code name: 'Joe's Stuff'", gold: true),
            CaptionBeat(t1: "1945 Trademark: TEFLON", t2: "Meanwhile in Minnesota: Joseph Simons & 3M", t3: "Electrochemical fluorination births water-soluble C8 and PFOS", gold: false)
        ]
    ),
    "act03_p1": SegmentSpec(
        chapterBanner: "ACT III · WASHINGTON WORKS & THE NON-STICK PAN",
        brollFile: "vid03_1950s_kitchen_housewife_appliances.mp4", brollOffset: 65.0,
        imgA: "act04_01_ohio_river_parkersburg", stampA: "WASHINGTON WORKS (1951) // PARKERSBURG, WEST VIRGINIA",
        imgB: "act03_01_teflon_nonstick_pan", stampB: "MARC & COLETTE GRÉGOIRE // TEFAL NON-STICK SKILLET (1954–1956)",
        module: .schematic(title: "1951 · Why DuPont Bought 3M's 'C-8' Surfactant", steps: [
            ("Dry TFE Polymerization Risk", "Runaway exothermic heat & factory explosion hazard"),
            ("Aqueous Dispersion Solution", "3M's C8 (PFOA) acted as fluorinated 'soap' in water vats"),
            ("1951 3M Handling Warning", "Incinerate or reclaim C8 waste — never flush into rivers")
        ]),
        beats: [
            CaptionBeat(t1: "1951 · Washington Works, Parkersburg WV", t2: "DuPont Buys Barrels of 'C-8' Surfactant from 3M", t3: "3M warned in 1951: incinerate waste, never flush into surface rivers", gold: true),
            CaptionBeat(t1: "1954–1961 · Tefal & The Happy Pan", t2: "Colette Grégoire's Kitchen Question Launches an Era", t3: "Millions of non-stick pans enter European and American homes", gold: false)
        ]
    ),
    "act03_p2": SegmentSpec(
        chapterBanner: "ACT III · SCOTCHGARD & FIRST TOXICITY ALARMS",
        brollFile: "vid03_1950s_kitchen_housewife_appliances.mp4", brollOffset: 140.0,
        imgA: "act03_01_teflon_nonstick_pan", stampA: "3M SCOTCHGARD (1956) & DUPONT HASKELL TOXICOLOGY LAB (1961)",
        imgB: "act02_01_dupont_experimental_station", stampB: "DOROTHY HOOD MEMO (1961) // 'HANDLE WITH EXTREME CARE'",
        module: .thresholdCurve(title: "Early Corporate Lab Red Flags (1950–1962)", thresholdLabel: "260°C – 300°C Thermal PTFE Fume Breakdown", items: [
            ("1956 Stanford Study: Binds Human Plasma Proteins", 0.55, false),
            ("1961 Dorothy Hood (DuPont): Enlarged Animal Livers", 0.78, true),
            (">260°C 'Teflon Shakes' (40°C Worker Fevers / Lethal to Birds)", 0.98, true)
        ]),
        beats: [
            CaptionBeat(t1: "1953–1956 · Patsy Sherman & Scotchgard", t2: "A Spilled Drop on a Canvas Sneaker Coats the Modern World", t3: "Sofas, carpets, raincoats, and fast-food boxes wrapped in PFOS", gold: false),
            CaptionBeat(t1: "1961 · Dorothy Hood's Locked Warning", t2: "DuPont Chief Toxicologist Finds Enlarged Livers at Low Doses", t3: "Plus 40°C 'polymer fume fever' in workers smoking PTFE-dusted cigarettes", gold: true)
        ]
    ),
    "act03_p3": SegmentSpec(
        chapterBanner: "ACT III · U.S.S. FORRESTAL & GLOBAL AFFF FOAM",
        brollFile: "vid04_military_firefighting_foam_navy.mp4", brollOffset: 65.0,
        imgA: "act03_02_uss_forrestal_1967_fire", stampA: "U.S. NAVY ARCHIVE USN-1124775 // U.S.S. FORRESTAL FIRE · 29 JUL 1967",
        imgB: "act03_03_afff_foam_airport_test", stampB: "AQUEOUS FILM-FORMING FOAM (AFFF) // MILITARY & AIRPORT MANDATE",
        module: .schematic(title: "July 29, 1967 · How AFFF Spread PFOS Worldwide", steps: [
            ("U.S.S. Forrestal Flight-Deck Inferno", "134 sailors killed — jet-fuel fires overwhelmed water"),
            ("3M + Naval Research Lab: AFFF", "PFOS liquid film suffocated blazing jet fuel in <30 seconds"),
            ("Unseen Aquifer Consequence", "Weekly foam drills soaked groundwater beneath hundreds of towns")
        ]),
        beats: [
            CaptionBeat(t1: "July 29, 1967 · U.S.S. Forrestal Disaster", t2: "134 Sailors Killed in Gulf of Tonkin Flight-Deck Inferno", t3: "Catalyzed worldwide military and airport mandate for PFOS foam", gold: true),
            CaptionBeat(t1: "Aqueous Film-Forming Foam (AFFF)", t2: "Miracle Life-Saver on Runways — Time Bomb in Groundwater", t3: "Millions of gallons washed off tarmacs straight into drinking aquifers", gold: false)
        ]
    ),
    "act04_p1": SegmentSpec(
        chapterBanner: "ACT IV · THE 1975 BLOOD BANK LIE & TSCA",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 190.0,
        imgA: "act01_01_blood_vials_lab", stampA: "TAVES & GUY NMR BLOOD STUDY // UNIVERSITY OF ROCHESTER (1975–1976)",
        imgB: "extra05_epa_washington_hq", stampB: "TOXIC SUBSTANCES CONTROL ACT (1976) // SECTION 8(e) CONCEALMENT",
        module: .chromatogram(title: "1976 · 3M Secret Chemolite Worker Blood Assay", peakLabel: "1,000x Higher Organic Fluorine in 3M Workers", subLabel: "3M pleaded ignorance to Taves & Guy — and notified neither public nor EPA"),
        beats: [
            CaptionBeat(t1: "1975 · The Taves & Guy Phone Call", t2: "Academic Researchers Spot Mystery Organic Fluorine in U.S. Blood", t3: "3M pleaded ignorance — then secretly confirmed it was PFOS in 1976", gold: true),
            CaptionBeat(t1: "1,000× Higher in Factory Workers", t2: "1976 Toxic Substances Control Act Section 8(e) Ignored", t3: "Both 3M and DuPont kept human blood accumulation files locked", gold: false)
        ]
    ),
    "act04_p2": SegmentSpec(
        chapterBanner: "ACT IV · MARCH 1981: THE TEFLON LINE BIRTH DEFECTS",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 65.0,
        imgA: "act04_01_ohio_river_parkersburg", stampA: "WASHINGTON WORKS MEDICAL LOGS // TEFLON DIVISION (JAN–MAR 1981)",
        imgB: "extra06_ohio_river_barge_industrial", stampB: "SUE & WILLIAM 'BUCKY' BAILEY // BORN JANUARY 16, 1981",
        module: .memoCard(
            header: "CONFIDENTIAL // DUPONT MEDICAL SURVEILLANCE — MARCH 1981",
            subject: "SUBJECT: 3M RAT EYE TERATOLOGY & PREGNANT TEFLON WORKERS",
            line1A: "3M RAT STUDY: Unborn pups exposed to C-8 developed severe eye defects.",
            line1B: "PLANT AUDIT: 8 pregnant women tracked in Washington Works Teflon area.",
            line2A: "OUTCOME: 2 of 7 recorded births (29%) had severe eye & facial defects.",
            line2B: "CASE #1 (JAN 16, 1981): Bucky Bailey — 1 nostril, keyhole pupil, serrated lid.",
            footer: "INTERNAL STATUS: HIGHLY CONFIDENTIAL · DO NOT TRANSMIT TO EPA"
        ),
        beats: [
            CaptionBeat(t1: "1978–1979 · Worker Blood & Monkey Deaths", t2: "Medical Director Bruce Karrh Confirms C8 Accumulation", t3: "100% monkey mortality at high doses withheld from federal regulators", gold: false),
            CaptionBeat(t1: "January 16, 1981 · William 'Bucky' Bailey", t2: "2 of 7 Babies Born to Teflon-Line Mothers Had Eye Defects", t3: "Human births mirrored 3M's rat fetus teratology warning", gold: true)
        ]
    ),
    "act04_p3": SegmentSpec(
        chapterBanner: "ACT IV · MAY 22, 1984: THE WILMINGTON BETRAYAL",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 125.0,
        imgA: "extra06_ohio_river_barge_industrial", stampA: "UNDERCOVER TAP WATER SAMPLING // LUBECK WV & LITTLE HOCKING OH (1984)",
        imgB: "act04_01_ohio_river_parkersburg", stampB: "WILMINGTON CORPORATE HEADQUARTERS // MAY 22, 1984 MINUTES",
        module: .memoCard(
            header: "MINUTES // DUPONT CORPORATE HEADQUARTERS — MAY 22, 1984",
            subject: "SUBJECT: OFF-SITE DRINKING WATER C-8 & LIABILITY OPTIONS",
            line1A: "TAP WATER ASSAY: Little Hocking OH & Lubeck WV = 1.50 to 3.55 ppb C-8.",
            line1B: "(More than 3x above DuPont internal 1.0 ppb Community Exposure Limit).",
            line2A: "ECONOMIC FINDING: Emission abatement 'not economically attractive'.",
            line2B: "DECISION: Protect $100M+/yr Teflon profit · Escalate production & dumping.",
            footer: "7,100+ TONS DISCHARGED INTO DRY RUN LANDFILL & OHIO RIVER"
        ),
        beats: [
            CaptionBeat(t1: "April 1981 · Study Quietly Terminated", t2: "Women Pulled Off C8 Lines — Mothers Told 'No Connection'", t3: "Human birth-defect data hidden from both 3M and the U.S. EPA", gold: false),
            CaptionBeat(t1: "May 22, 1984 · Wilmington Boardroom Choice", t2: "Undercover Tap Jugs Found 3.55 ppb vs. 1.0 ppb Secret Limit", t3: "Executives judged cleanup 'not economically attractive' — and doubled dumping", gold: true)
        ]
    ),
    "act05_p1": SegmentSpec(
        chapterBanner: "ACT V · 66 ACRES ABOVE DRY RUN CREEK",
        brollFile: "vid06_cattle_ranch_agriculture.mp4", brollOffset: 65.0,
        imgA: "act05_01_hereford_cattle_pasture", stampA: "WILBUR EARL TENNANT FARM // DRY RUN CREEK, PARKERSBURG WV",
        imgB: "act05_02_chemical_foam_polluted_creek", stampB: "DRY RUN LANDFILL (OPENED 1984) // 7,100 TONS OF C-8 SLUDGE",
        module: .riverMap(riverName: "Dry Run Landfill → Dry Run Creek Drainage Path", nodes: [
            ("Dry Run Landfill (66 Acres)", "7,100 tons of C-8 sludge buried in unlined trenches"),
            ("Subsurface Outfall Pipe", "Drained straight into Wilbur Tennant's pasture stream"),
            ("Tennant Hereford Pastures", "280 prize beef cattle drank downstream every afternoon")
        ]),
        beats: [
            CaptionBeat(t1: "Wilbur Earl Tennant · Dry Run Creek", t2: "Fourth-Generation West Virginia Hereford Cattleman", t3: "Refused DuPont's land agents — until sick brother Jim sold 66 upstream acres", gold: false),
            CaptionBeat(t1: "7,100 Tons of Concentrated C8 Sludge", t2: "Promised as a 'Non-Hazardous' Construction Rubble Dump", t3: "Unlined trenches drained straight into the cattle's drinking stream", gold: true)
        ]
    ),
    "act05_p2": SegmentSpec(
        chapterBanner: "ACT V · TWO-FOOT FOAM & 153 DYING CATTLE",
        brollFile: "vid06_cattle_ranch_agriculture.mp4", brollOffset: 135.0,
        imgA: "act05_02_chemical_foam_polluted_creek", stampA: "SURFACTANT FOAM BANKS // DRY RUN CREEK DOWNSTREAM OF DUPONT",
        imgB: "act05_01_hereford_cattle_pasture", stampB: "SEVERE FLUOROSIS & TUMORS // 153 TO 280 CATTLE LOST (1990s)",
        module: .thresholdCurve(title: "Dry Run Creek Biological Collapse (1988–1998)", thresholdLabel: "Acute Organ & Fluoride Toxicity Indicators", items: [
            ("2-Foot White Surfactant Foam Banks on Creek", 0.65, false),
            ("Blackened Crumbling Teeth & Cloudy Blue Calf Eyes", 0.86, true),
            ("153+ Dead Cattle Buried (Nearly 280 Total Herd Lost)", 1.00, true)
        ]),
        beats: [
            CaptionBeat(t1: "Silence Along the Creek Banks", t2: "Two-Foot Banks of Unpoppable White Surfactant Foam", t3: "Dead minnows, frogs, rabbits, and bleeding white-tailed deer", gold: false),
            CaptionBeat(t1: "153 Dead Cattle · Blackened Teeth", t2: "Calves Born Dead with Deformed Blue Eyes Like the 1981 Files", t3: "Gentle hand-fed cows turned blind and erratic before collapsing", gold: true)
        ]
    ),
    "act05_p3": SegmentSpec(
        chapterBanner: "ACT V · THE VHS CAMCORDER IN A COMPANY TOWN",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 185.0,
        imgA: "act04_01_ohio_river_parkersburg", stampA: "PARKERSBURG COMPANY TOWN // LOCAL VETS & OFFICIALS SILENT",
        imgB: "act05_02_chemical_foam_polluted_creek", stampB: "WILBUR TENNANT HOME VHS AUTOPSIES (1996–1998)",
        module: .memoCard(
            header: "OFFICIAL REPORT // WV DEP & DUPONT VETERINARY PANEL",
            subject: "SUBJECT: TENNANT CATTLE MORTALITY INVESTIGATION",
            line1A: "PANEL MAKEUP: Half DuPont-selected veterinarians, half regulators.",
            line1B: "TESTING: Zero analysis of Dry Run Landfill for C-8 / PFOA.",
            line2A: "OFFICIAL BLAME: Accused Wilbur Tennant of 'poor nutrition & husbandry'.",
            line2B: "WILBUR'S COUNTERMEASURES: Filmed green livers & tumors on VHS tape.",
            footer: "NEXT STOP: NEIGHBOR ALMA WHITE'S GRANDSON IN CINCINNATI"
        ),
        beats: [
            CaptionBeat(t1: "Alone in a DuPont Company Town", t2: "Local Veterinarians Refused to Write Autopsy Reports", t3: "Wilbur bought a VHS camcorder and filmed green organs in the mud", gold: false),
            CaptionBeat(t1: "Blamed for Starving His Own Herd", t2: "Joint DuPont-State Panel Never Tested for C8", t3: "One last hope: neighbor Alma White's grandson in Cincinnati", gold: true)
        ]
    ),
    "act06_p1": SegmentSpec(
        chapterBanner: "ACT VI · THE CORPORATE INSIDER IN CINCINNATI",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 95.0,
        imgA: "act06_01_cincinnati_courthouse_law", stampA: "TAFT STETTINIUS & HOLLISTER LLP // CINCINNATI, OHIO (OCT 1998)",
        imgB: "act05_01_hereford_cattle_pasture", stampB: "WILBUR & SANDRA TENNANT // BOXES OF VHS TAPES (JAN 1999)",
        module: .schematic(title: "October 1998 · History's Unlikeliest Whistleblower", steps: [
            ("Rob Bilott (Age 33, New Partner)", "Corporate defense lawyer who represented big chemical firms"),
            ("Grandmother Alma White's Call", "Connected Parkersburg cattleman Wilbur Tennant to Cincinnati"),
            ("January 1999 VCR Screening", "Wilbur's VHS footage shattered Bilott's corporate worldview")
        ]),
        beats: [
            CaptionBeat(t1: "October 1998 · Robert Bilott", t2: "Newly Minted Corporate Chemical Defense Partner at Taft LLP", t3: "He normally defended chemical giants alongside DuPont's lawyers", gold: false),
            CaptionBeat(t1: "The VHS Tape in the Darkened Room", t2: "January 1999 · Wilbur & Sandra Drive 3 Hours to Cincinnati", t3: "Watching blackened cattle teeth and green organs changed history", gold: true)
        ]
    ),
    "act06_p2": SegmentSpec(
        chapterBanner: "ACT VI · THE 'C-8' FOOTNOTE & 110,000 PAGES",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 220.0,
        imgA: "act06_02_archival_document_boxes", stampA: "FEDERAL COURT COMPULSION ORDER // 110,000+ SCRAMBLED DUPONT PAGES",
        imgB: "act06_01_cincinnati_courthouse_law", stampB: "U.S. DISTRICT COURT DISCOVERY // WINTER 2000 TIMELINE RECONSTRUCTION",
        module: .schematic(title: "1999–2000 · Pulling One Unregulated Thread", steps: [
            ("One Cryptic Footnote: 'C-8'", "Absent from every EPA Superfund & Clean Water Act registry"),
            ("Insider Discovery Strategy", "Bilott knew exactly where private toxicology archives were kept"),
            ("110,000-Page Paper Avalanche", "Sorted chronologically across Bilott's office carpet all winter")
        ]),
        beats: [
            CaptionBeat(t1: "Two Characters in an EPA Footnote: 'C-8'", t2: "Not Listed on Any Federal Regulated Chemical Database", t3: "As a defense insider, Bilott knew the truth sat in DuPont's private vaults", gold: true),
            CaptionBeat(t1: "110,000 Pages Dumped in Bankers' Boxes", t2: "Winter 2000 · Crawling Across a Carpet of Yellowing Memos", t3: "Reconstructing half a century of suppressed lab books in strict order", gold: false)
        ]
    ),
    "act06_p3": SegmentSpec(
        chapterBanner: "ACT VI · THE 972-PAGE BOMBSHELL TO THE EPA",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 90.0,
        imgA: "extra05_epa_washington_hq", stampA: "MARCH 6, 2001 // 972-PAGE PUBLIC DISCLOSURE + 139 DUPONT EXHIBITS",
        imgB: "act06_02_archival_document_boxes", stampB: "DUPONT IN-HOUSE EMAIL (2000) // 'SHIT IS ABOUT TO HIT THE FAN IN WV'",
        module: .memoCard(
            header: "PUBLIC-INTEREST DISCLOSURE // ROBERT BILOTT TO U.S. EPA & DOJ",
            subject: "DATE: MARCH 6, 2001 · 972 PAGES · 139 INTERNAL EXHIBITS",
            line1A: "1998 PRIMATE STUDY: Rhesus monkeys died even at the LOWEST C-8 dose.",
            line1B: "ZERO SAFE THRESHOLD: No safe exposure level established in primates.",
            line2A: "MAY 2000 DIVERGENCE: 3M exits PFOS/C-8 — DuPont builds NC C-8 plant!",
            line2B: "COUNSEL EMAIL (2000): 'The shit is about to hit the fan in West Virginia.'",
            footer: "70,000 OHIO VALLEY RESIDENTS DRINKING CONTAMINATED TAP WATER"
        ),
        beats: [
            CaptionBeat(t1: "1998 Monkey Study: Fatal at Lowest Dose", t2: "3M Quits C8 in May 2000 — DuPont Builds Its Own Plant in NC", t3: "Internal lawyer email: 'The shit is about to hit the fan in WV'", gold: false),
            CaptionBeat(t1: "March 6, 2001 · The 972-Page Letter", t2: "139 Internal DuPont Exhibits Mailed to U.S. EPA & Attorney General", t3: "70,000 Ohio River residents were drinking C8 that very morning", gold: true)
        ]
    ),
    "act07_p1": SegmentSpec(
        chapterBanner: "ACT VII · LEACH CLASS ACTION & THE LEGAL CATCH-22",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 85.0,
        imgA: "act06_01_cincinnati_courthouse_law", stampA: "LEACH V. E. I. DU PONT (AUG 2001) // 70,000 WATER-DISTRICT PLAINTIFFS",
        imgB: "act04_01_ohio_river_parkersburg", stampB: "SIX POISONED WATER DISTRICTS // WV & OHIO (>= 0.05 PPB C-8)",
        module: .riverMap(riverName: "Six Contaminated Ohio River Water Districts (70,000 People)", nodes: [
            ("Lubeck & Mason County, WV", "Public wells laced downstream of Washington Works"),
            ("Little Hocking & Belpre, OH", "Airborne stack plumes + river aquifer infiltration"),
            ("Tuppers Plains & Pomeroy, OH", "Class-action threshold: >= 0.05 ppb (50 ppt) PFOA")
        ]),
        beats: [
            CaptionBeat(t1: "Emergency Gag Order Thrown Out", t2: "August 2001 · Leach Class Action for 70,000 Residents", t3: "Six contaminated public water districts across West Virginia and Ohio", gold: false),
            CaptionBeat(t1: "The Cruelest Catch-22 in Toxic Law", t2: "By Hiding C8 for 50 Years, DuPont Prevented Human Studies", t3: "In 2004, Bilott turned DuPont's $70M+ settlement into a scientific weapon", gold: true)
        ]
    ),
    "act07_p2": SegmentSpec(
        chapterBanner: "ACT VII · 69,030 VIALS OF BLOOD: C8 HEALTH PROJECT",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 175.0,
        imgA: "act07_01_epidemiology_blood_centrifuge", stampA: "C8 HEALTH PROJECT (2005–2012) // 69,030 RESIDENTS BLOOD-TESTED",
        imgB: "act01_01_blood_vials_lab", stampB: "INDEPENDENT C8 SCIENCE PANEL // FLETCHER · STEENLAND · SAVITZ",
        module: .serumBars(rows: [
            ("U.S. General Population Median", "4.0 ng/mL Serum PFOA", 0.05, false),
            ("Mid-Ohio Valley 69,030 Mean", "83.0 ng/mL (20x National Median)", 0.42, true),
            ("Little Hocking, Ohio Residents", "228.0 ng/mL (nearly 60x National Median)", 0.98, true)
        ]),
        beats: [
            CaptionBeat(t1: "69,030 Citizens Rolled Up Their Sleeves", t2: "80% of the Entire Region Funded an Independent Science Panel", t3: "Little Hocking blood carried nearly 60× the national average of C8", gold: true),
            CaptionBeat(t1: "Seven Years Waiting for Science (2005–2012)", t2: "EPA's Record $16.5M Fine Equaled <48 Hours of DuPont Revenue", t3: "Wilbur (2009) and Sandra Tennant (2011) passed away before final victory", gold: false)
        ]
    ),
    "act07_p3": SegmentSpec(
        chapterBanner: "ACT VII · SIX DISEASES & THE $670.7 MILLION VERDICT",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 155.0,
        imgA: "act06_01_cincinnati_courthouse_law", stampA: "COLUMBUS FEDERAL BELLWETHER JURIES (2015–2017) // $670.7M SETTLEMENT",
        imgB: "act07_01_epidemiology_blood_centrifuge", stampB: "C8 SCIENCE PANEL VERDICT (2012) // 6 PROBABLE-LINK HUMAN DISEASES",
        module: .diseaseMatrix(showVerdicts: true),
        beats: [
            CaptionBeat(t1: "October 2012 · Six Probable-Link Diseases", t2: "Kidney & Testicular Cancer · Colitis · Thyroid · Preeclampsia · Cholesterol", t3: "3,535 sick residents filed injury claims under the binding 2005 pact", gold: true),
            CaptionBeat(t1: "The 884-Year Delay Strategy Collapses", t2: "Bartlett ($1.6M) · Freeman ($5.6M) · Vigneron ($12.5M Punitive)", t3: "February 2017: DuPont & Chemours surrender for $670.7 million", gold: true)
        ]
    ),
    "act08_p1": SegmentSpec(
        chapterBanner: "ACT VIII · FATTY-ACID MIMICRY IN HUMAN BLOOD",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 110.0,
        imgA: "act01_03_pfoa_3d_molecule", stampA: "MOLECULAR MIMICRY // C8 PFOA VS. NATURAL 8-CARBON CAPRYLIC ACID",
        imgB: "act04_02_pfos_3d_structure", stampB: "HUMAN SERUM ALBUMIN BINDING // LIVER, THYROID & PLACENTAL TRANSPORT",
        module: .serumBars(rows: [
            ("Male Laboratory Rat Half-Life", "2 to 4 Days (Rapid Excretion)", 0.03, false),
            ("Human PFOA (C8) Biological Half-Life", "2.3 to 3.8 Years (400x Longer!)", 0.68, true),
            ("Human PFOS Biological Half-Life", "4.8 to 5.4+ Years in Blood Plasma", 0.96, true)
        ]),
        beats: [
            CaptionBeat(t1: "400× Longer in Humans Than Male Rats", t2: "2–4 Days in Rats vs. 3.8 to 5.4 Years in Human Beings", t3: "Why early animal clearance studies misled regulators for decades", gold: true),
            CaptionBeat(t1: "Disguised as an Essential Fatty Acid", t2: "C8 Mimics Natural 8-Carbon Caprylic Acid", t3: "Rides Human Serum Albumin straight into liver, testes, and placenta", gold: false)
        ]
    ),
    "act08_p2": SegmentSpec(
        chapterBanner: "ACT VIII · THE OAT4 KIDNEY REABSORPTION TRAP",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 205.0,
        imgA: "act07_01_epidemiology_blood_centrifuge", stampA: "HUMAN PROXIMAL RENAL TUBULE // ORGANIC ANION TRANSPORTER 4 (OAT4)",
        imgB: "act01_01_blood_vials_lab", stampB: "CLOSED BIOLOGICAL RECIRCULATION // KIDNEY + BILE REABSORPTION",
        module: .kidneyLoop(showPlasmaTrial: false),
        beats: [
            CaptionBeat(t1: "Organic Anion Transporter 4 (OAT4)", t2: "Your Own Kidneys Pump PFAS Back Out of Urine Into Blood", t3: "Evolved to save nutrients — tricked into trapping synthetic fluorochemicals", gold: true),
            CaptionBeat(t1: "A Closed Recirculation Reservoir", t2: "Renal OAT4 Reabsorption + Intestinal Bile Re-Uptake", t3: "And as C8 was phased out in 2016, one chemical became 15,000", gold: false)
        ]
    ),
    "act08_p3": SegmentSpec(
        chapterBanner: "ACT VIII · GEN-X, CAPE FEAR & THE 15,000-MOLECULE HYDRA",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 150.0,
        imgA: "act08_01_cape_fear_river_nc", stampA: "CAPE FEAR RIVER, NORTH CAROLINA // 37 YEARS OF GEN-X DISCHARGE",
        imgB: "extra02_ptfe_chemical_structure", stampB: "OECD REGISTRY // 12,000 TO 15,000 DISTINCT PFAS ACROSS 200 INDUSTRIES",
        module: .riverMap(riverName: "Cape Fear River Watershed · Regrettable Substitution", nodes: [
            ("Fayetteville Works Plant, NC", "Discharged Gen-X fluoroethers from 1980 to 2017"),
            ("Wilmington Municipal Intakes", "250,000 residents — standard plants filtered 0% of Gen-X"),
            ("15,000 Global PFAS Variants", "Wrappers, cosmetics, waterproof gear & farmland biosolids")
        ]),
        beats: [
            CaptionBeat(t1: "Regrettable Substitution · Gen-X", t2: "37 Years of Unregulated Dumping Into North Carolina's Cape Fear River", t3: "250,000 Wilmington residents exposed until Detlef Knappe's 2016–2017 discovery", gold: true),
            CaptionBeat(t1: "12,000 to 15,000 Distinct PFAS Today", t2: "Popcorn Bags, Mascara, Outdoor Gear, Chips & Sewage Biosolids", t3: "Treated municipal sludge fertilizer poisoned dairy farms across America", gold: false)
        ]
    ),
    "act09_p1": SegmentSpec(
        chapterBanner: "ACT IX · RAINWATER CROSSES A PLANETARY BOUNDARY",
        brollFile: "vid08_clean_drinking_water_treatment.mp4", brollOffset: 65.0,
        imgA: "act09_01_antarctica_tibetan_rain_ice", stampA: "COUSINS ET AL. (AUG 2022) // STOCKHOLM UNIVERSITY & ETH ZURICH",
        imgB: "act08_01_cape_fear_river_nc", stampB: "OCEAN SEA-SPRAY AEROSOL CYCLE // GLOBAL TROPOSPHERIC FALLOUT",
        module: .schematic(title: "August 2022 · Global Rainwater Planetary Boundary", steps: [
            ("Ocean Surface Microlayer", "Crashing waves launch PFAS-rich sea-spray aerosols skyward"),
            ("Tibetan Plateau to Antarctica", "Every remote rain & snow sample exceeded EPA lifetime limits"),
            ("Novel Entities Boundary Crossed", "Synthetic C–F cycle now spans the entire Earth atmosphere")
        ]),
        beats: [
            CaptionBeat(t1: "August 2022 · Stockholm University & ETH Zurich", t2: "Ocean Waves Launch PFAS Aerosols Back Into Global Storm Clouds", t3: "Even rain falling on Antarctica and Tibet exceeds lifetime advisories", gold: true),
            CaptionBeat(t1: "A Planetary Boundary Crossed", t2: "Novel Synthetic Entities Saturating Earth's Hydrologic Cycle", t3: "Faster than geological sedimentation can ever remove them", gold: false)
        ]
    ),
    "act09_p2": SegmentSpec(
        chapterBanner: "ACT IX · $4 BILLION PROFIT VS. $17.5 TRILLION COST",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 215.0,
        imgA: "act06_02_archival_document_boxes", stampA: "CHEMSEC ECONOMIC AUDIT (MAY 2023) // TOP 12 GLOBAL PFAS PRODUCERS",
        imgB: "act09_01_antarctica_tibetan_rain_ice", stampB: "FOREVER POLLUTION PROJECT // 23,000+ CONTAMINATED SITES IN EUROPE",
        module: .planetaryScale(showEPALimit: false),
        beats: [
            CaptionBeat(t1: "$4 Billion Profit vs. $17.5 Trillion Cost", t2: "May 2023 ChemSec Audit of the World's 12 Largest PFAS Makers", t3: "For every $1 of corporate profit, society inherits $4,375 in damage", gold: true),
            CaptionBeat(t1: "23,000+ Contaminated Sites Across Europe", t2: "€52B to €84B Annual Healthcare & Water Cleanup Burden", t3: "Trillions in public medical debt disguised as cheap convenience", gold: false)
        ]
    ),
    "act09_p3": SegmentSpec(
        chapterBanner: "ACT IX · APRIL 2024: THE 4.0 PPT NATIONAL STANDARD",
        brollFile: "vid08_clean_drinking_water_treatment.mp4", brollOffset: 115.0,
        imgA: "extra05_epa_washington_hq", stampA: "U.S. EPA FINAL RULE (10 APR 2024) // 4.0 PPT ENFORCEABLE PFOA/PFOS MCL",
        imgB: "act10_01_activated_carbon_water_plant", stampB: "3M ($10.3B–$12.5B) & DUPONT/CHEMOURS ($1.185B) WATER SETTLEMENTS",
        module: .planetaryScale(showEPALimit: true),
        beats: [
            CaptionBeat(t1: "$13+ Billion in Water Settlements · 3M Exits", t2: "EU Moves to Ban 10,000+ PFAS as an Entire Chemical Class", t3: "Shutting the legal door on regrettable substitution", gold: false),
            CaptionBeat(t1: "April 10, 2024 · 4.0 Parts Per Trillion", t2: "4 Drops Across 20 Olympic Pools — 250× Stricter Than DuPont's 1984 Limit", t3: "Health-based goal set at 0.0 ppt for over 100 million Americans", gold: true)
        ]
    ),
    "act10_p1": SegmentSpec(
        chapterBanner: "ACT X · CAN WE CLEAR PFAS FROM HUMAN BLOOD?",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 135.0,
        imgA: "act01_01_blood_vials_lab", stampA: "JAMA NETWORK OPEN (APR 2022) // 285 AUSTRALIAN FIREFIGHTERS RCT",
        imgB: "act03_03_afff_foam_airport_test", stampB: "DR. ROBIN GASIOROWSKI // PLASMA APHERESIS EVERY 6 WEEKS (-30%)",
        module: .kidneyLoop(showPlasmaTrial: true),
        beats: [
            CaptionBeat(t1: "2022 Australian Firefighter Clinical Trial", t2: "285 AFFF-Exposed Firefighters Tracked Over 12 Months (JAMA)", t3: "Plasma donation every 6 weeks reduced serum PFAS by ~30%", gold: true),
            CaptionBeat(t1: "The Ethical Catch of Plasma Removal", t2: "Therapeutic Discard vs. Transfusion + Gut Bile-Acid Binders", t3: "Intercepting enterohepatic reabsorption before it recycles", gold: false)
        ]
    ),
    "act10_p2": SegmentSpec(
        chapterBanner: "ACT X · REVERSE OSMOSIS & THE LANDFILL PARADOX",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 70.0,
        imgA: "act10_01_activated_carbon_water_plant", stampA: "MUNICIPAL & HOME BARRIERS // GAC · ION EXCHANGE · REVERSE OSMOSIS",
        imgB: "extra05_epa_washington_hq", stampB: "SPENT FILTER PARADOX // SEPARATION IS NOT MOLECULAR DESTRUCTION",
        module: .thresholdCurve(title: "Water Filtration Removal Efficiency (Long & Short Chain)", thresholdLabel: "Warning: Boiling Water Concentrates PFAS", items: [
            ("Granular Activated Carbon (Long-Chain Good / GenX Slips)", 0.68, false),
            ("Positively Charged Ion-Exchange Resins (IX)", 0.88, false),
            ("High-Pressure Reverse Osmosis (95% – 99%+ All PFAS)", 0.98, true)
        ]),
        beats: [
            CaptionBeat(t1: "Never Boil Water to Remove PFAS", t2: "GAC Carbon · Ion-Exchange Resins · Reverse Osmosis (99%)", t3: "Forcing water through membranes tight enough to block C–F chains", gold: false),
            CaptionBeat(t1: "Capture Alone Does Not Kill 'Forever'", t2: "Spent Filters Leach From Landfills & Under-Heated Incinerators", t3: "Chemists needed an Achilles' heel to shatter the C–F bond itself", gold: true)
        ]
    ),
    "act10_p3": SegmentSpec(
        chapterBanner: "ACT X · SHATTERING 'FOREVER' (DMSO + NaOH & SCWO)",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 115.0,
        imgA: "act01_02_korean_war_medics_1950", stampA: "1950 KOREAN WAR BASELINE TO 2022 SCIENCE BREAKTHROUGH",
        imgB: "act04_02_pfos_3d_structure", stampB: "TRANG & DICHTEL (SCIENCE, AUG 2022) // 80–120°C DMSO + NaOH",
        module: .bondEnergy(showDecarb: true),
        beats: [
            CaptionBeat(t1: "August 18, 2022 · Trang & Dichtel (Science)", t2: "Low-Temperature (80–120°C) DMSO + NaOH 'Molecular Beheading'", t3: "Decarboxylating PFOA's acid head collapses C–F chains into safe F⁻ ions", gold: true),
            CaptionBeat(t1: "Supercritical Water Oxidation (>374°C, 218 atm)", t2: "Obliterating 99.99% of Tough Sulfonates Like PFOS in Seconds", t3: "Turning indestructible waste back into mineral salt, water, and CO₂", gold: false),
            CaptionBeat(t1: "Even 'Forever' Does Not Get the Final Word", t2: "From a Sawed 1938 Cylinder to Every Bloodstream on Earth", t3: "Lucidome · Investigative Science Documentary", gold: true)
        ]
    )
]

// ============================================================================
// PRE-CACHED BITMAPS & PRE-SCALED IMAGES (MASSIVE SPEEDUP: ~100+ FPS!)
// ============================================================================
let rgbSpace = CGColorSpaceCreateDeviceRGB()
let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

func buildPreCachedBaseCanvas() -> CGImage {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: rgbSpace, bitmapInfo: bitmapInfo)!
    let gradColors = [cgColor(34, 28, 22, 1.0), cgColor(19, 16, 13, 1.0), cgColor(10, 9, 8, 1.0)] as CFArray
    let locs: [CGFloat] = [0.0, 0.62, 1.0]
    let grad = CGGradient(colorsSpace: rgbSpace, colors: gradColors, locations: locs)!
    let c = CGPoint(x: CGFloat(W) * 0.5, y: CGFloat(H) * 0.54)
    ctx.drawRadialGradient(grad, startCenter: c, startRadius: 0, endCenter: c, endRadius: 1120, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

    ctx.setStrokeColor(cgColor(242, 239, 233, 0.038))
    ctx.setLineWidth(1.0)
    var gx: CGFloat = 0
    while gx < CGFloat(W) {
        ctx.move(to: CGPoint(x: gx, y: 0))
        ctx.addLine(to: CGPoint(x: gx, y: CGFloat(H)))
        gx += 48.0
    }
    var gy: CGFloat = 0
    while gy < CGFloat(H) {
        ctx.move(to: CGPoint(x: 0, y: gy))
        ctx.addLine(to: CGPoint(x: CGFloat(W), y: gy))
        gy += 48.0
    }
    ctx.strokePath()
    return ctx.makeImage()!
}

func drawText(
    _ ctx: CGContext, _ text: String, x: CGFloat, y: CGFloat, size: CGFloat,
    weight: NSFont.Weight = .medium, color: NSColor = colIvory, alpha: CGFloat = 1.0,
    mono: Bool = false, alignRight: Bool = false
) {
    if alpha <= 0.01 { return }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let font = mono ? NSFont.monospacedSystemFont(ofSize: size, weight: weight) : NSFont.systemFont(ofSize: size, weight: weight)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(calibratedWhite: 0.0, alpha: 0.65 * alpha)
    shadow.shadowBlurRadius = 6.0
    shadow.shadowOffset = NSSize(width: 0, height: -2)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color.withAlphaComponent(color.alphaComponent * alpha),
        .shadow: shadow
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let sz = attrStr.size()
    attrStr.draw(at: NSPoint(x: alignRight ? (x - sz.width) : x, y: y))
    NSGraphicsContext.restoreGraphicsState()
}

func buildPreCachedVignette() -> CGImage {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: rgbSpace, bitmapInfo: bitmapInfo)!
    let vigColors = [cgColor(0, 0, 0, 0.0), cgColor(0, 0, 0, 0.48)] as CFArray
    let locs: [CGFloat] = [0.52, 1.0]
    let grad = CGGradient(colorsSpace: rgbSpace, colors: vigColors, locations: locs)!
    let c = CGPoint(x: CGFloat(W) * 0.5, y: CGFloat(H) * 0.5)
    ctx.drawRadialGradient(grad, startCenter: c, startRadius: 300, endCenter: c, endRadius: 1120, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    drawText(ctx, "Lu · LUCIDOME ARCHIVE", x: 1852, y: 36, size: 15, weight: .semibold, color: colIvory, alpha: 0.34, alignRight: true)
    return ctx.makeImage()!
}

var imageCache: [String: CGImage] = [:]
func loadPreScaledImage(_ slug: String) -> CGImage? {
    if let hit = imageCache[slug] { return hit }
    let fm = FileManager.default
    guard let files = try? fm.contentsOfDirectory(atPath: imgDir),
          let match = files.first(where: { $0.hasPrefix(slug) }),
          let nsImg = NSImage(contentsOfFile: "\(imgDir)/\(match)") else { return nil }
    var rect = CGRect(origin: .zero, size: nsImg.size)
    guard let raw = nsImg.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return nil }

    let maxDim: CGFloat = 1100.0
    let rw = CGFloat(raw.width), rh = CGFloat(raw.height)
    if max(rw, rh) <= maxDim {
        imageCache[slug] = raw
        return raw
    }
    let sc = maxDim / max(rw, rh)
    let nw = Int(rw * sc), nh = Int(rh * sc)
    guard let c = CGContext(data: nil, width: nw, height: nh, bitsPerComponent: 8, bytesPerRow: nw * 4, space: rgbSpace, bitmapInfo: bitmapInfo) else {
        imageCache[slug] = raw
        return raw
    }
    c.interpolationQuality = .high
    c.draw(raw, in: CGRect(x: 0, y: 0, width: nw, height: nh))
    let scaled = c.makeImage() ?? raw
    imageCache[slug] = scaled
    return scaled
}

// Fast looping pre-graded B-Roll reader (downscaled to 960x540 for warm atmospheric Plane 1 backdrop = 4x faster!)
class LoopingBRoll {
    let asset: AVURLAsset
    let startOffset: Double
    var reader: AVAssetReader?
    var output: AVAssetReaderTrackOutput?
    var lastFrame: CGImage?
    var frameStep = 0

    init?(filename: String, startOffset: Double) {
        let path = "\(vidDir)/\(filename)"
        guard FileManager.default.fileExists(atPath: path) else { return nil }
        self.asset = AVURLAsset(url: URL(fileURLWithPath: path))
        self.startOffset = startOffset
        openReader(at: startOffset)
    }

    func openReader(at sec: Double) {
        guard let track = asset.tracks(withMediaType: .video).first,
              let r = try? AVAssetReader(asset: asset) else { return }
        let dur = CMTimeGetSeconds(asset.duration)
        let safeStart = (dur > sec + 8.0) ? sec : min(max(0.0, dur * 0.25), max(0.0, dur - 10.0))
        r.timeRange = CMTimeRange(start: CMTime(seconds: safeStart, preferredTimescale: 600), duration: CMTime(seconds: max(10.0, dur - safeStart - 3.0), preferredTimescale: 600))
        let settings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: 960,
            kCVPixelBufferHeightKey as String: 540
        ]
        let out = AVAssetReaderTrackOutput(track: track, outputSettings: settings)
        out.alwaysCopiesSampleData = false
        if r.canAdd(out) {
            r.add(out)
            r.startReading()
            self.reader = r
            self.output = out
        }
    }

    func nextFrame() -> CGImage? {
        guard let out = output else { return lastFrame }
        if let sb = out.copyNextSampleBuffer(), let pb = CMSampleBufferGetImageBuffer(sb) {
            CVPixelBufferLockBaseAddress(pb, .readOnly)
            let pw = CVPixelBufferGetWidth(pb), ph = CVPixelBufferGetHeight(pb)
            if let base = CVPixelBufferGetBaseAddress(pb),
               let c = CGContext(data: base, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: rgbSpace, bitmapInfo: bitmapInfo),
               let cg = c.makeImage() {
                lastFrame = cg
            }
            CVPixelBufferUnlockBaseAddress(pb, .readOnly)
            return lastFrame
        } else {
            // Reached end of archival clip -> loop seamlessly back to startOffset!
            openReader(at: startOffset)
            return lastFrame
        }
    }
}

func drawImageAspectFill(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, alpha: CGFloat = 1.0, desaturateOverlay: Bool = false) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.setAlpha(alpha)
    ctx.addRect(rect)
    ctx.clip()
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let sc = max(rect.width / iw, rect.height / ih) * zoom
    let dw = iw * sc, dh = ih * sc
    ctx.draw(img, in: CGRect(x: rect.midX - dw * 0.5, y: rect.midY - dh * 0.5, width: dw, height: dh))
    if desaturateOverlay {
        ctx.setBlendMode(.color)
        ctx.setFillColor(cgColor(36, 30, 24, 0.72))
        ctx.fill(rect)
    }
    ctx.restoreGState()
}

func drawImageAspectFit(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, alpha: CGFloat = 1.0) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.setAlpha(alpha)
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let sc = min(rect.width / iw, rect.height / ih) * zoom
    let dw = iw * sc, dh = ih * sc
    ctx.draw(img, in: CGRect(x: rect.midX - dw * 0.5, y: rect.midY - dh * 0.5, width: dw, height: dh))
    ctx.restoreGState()
}

func drawArchivalCard(_ ctx: CGContext, image: CGImage?, center: CGPoint, size: CGSize, angleDeg: CGFloat, zoom: CGFloat, alpha: CGFloat, stamp: String) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    ctx.rotate(by: angleDeg * .pi / 180.0)
    let outer = CGRect(x: -size.width * 0.5, y: -size.height * 0.5, width: size.width, height: size.height)
    let pad: CGFloat = 14.0, botPad: CGFloat = 38.0
    let inner = CGRect(x: outer.minX + pad, y: outer.minY + botPad, width: outer.width - pad * 2, height: outer.height - pad - botPad)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 24, color: cgColor(0, 0, 0, 0.70 * alpha))
    ctx.setFillColor(cgColor(240, 236, 226, alpha))
    ctx.fill(outer)
    ctx.restoreGState()

    if let img = image {
        drawImageAspectFill(ctx, img, in: inner, zoom: zoom, alpha: alpha)
        ctx.setStrokeColor(cgColor(40, 35, 28, 0.25 * alpha))
        ctx.setLineWidth(1.0)
        ctx.stroke(inner)
    }
    drawText(ctx, stamp, x: outer.minX + pad, y: outer.minY + 11, size: 12.5, weight: .medium, color: nsColor(65, 58, 48), alpha: alpha * 0.88, mono: true)
    ctx.restoreGState()
}

func drawBienacCaption(_ ctx: CGContext, beat: CaptionBeat, x: CGFloat, y: CGFloat, alpha: CGFloat) {
    if alpha <= 0.01 { return }
    let slide = (1.0 - alpha) * 14.0
    ctx.saveGState()
    ctx.setFillColor(cgColor(229, 201, 123, 0.85 * alpha))
    ctx.fill(CGRect(x: x - 18, y: y - 54 - slide, width: 3.0, height: 96.0))
    ctx.restoreGState()

    drawText(ctx, beat.t1, x: x, y: y - slide, size: 38, weight: .semibold, color: beat.gold ? colGold : colIvory, alpha: alpha)
    drawText(ctx, beat.t2, x: x, y: y - 35 - slide, size: 22.5, weight: .regular, color: colWarmGray, alpha: alpha)
    drawText(ctx, beat.t3, x: x, y: y - 62 - slide, size: 18.5, weight: .regular, color: colSlate, alpha: alpha)
}

func formatMMSS(_ sec: Double) -> String {
    let s = max(0, Int(sec))
    return String(format: "%02d:%02d", s / 60, s % 60)
}

// Render Right-Side Specialized Scientific / Legal / Map Module
func drawModule(_ ctx: CGContext, module: VisualModule, segProgress: CGFloat, localSec: CGFloat) {
    let mp = smoothStep(0.03, 0.16, segProgress)
    let rx: CGFloat = 970

    switch module {
    case let .chromatogram(title, peakLabel, subLabel):
        drawText(ctx, title, x: rx, y: 810, size: 21, weight: .semibold, color: colWarmGray, alpha: mp)
        let gy: CGFloat = 490, gw: CGFloat = 820
        ctx.setStrokeColor(cgColor(242, 239, 233, 0.24 * mp))
        ctx.setLineWidth(1.5)
        ctx.move(to: CGPoint(x: rx, y: gy))
        ctx.addLine(to: CGPoint(x: rx + gw, y: gy))
        ctx.strokePath()

        let traceP = smoothStep(1.2, 8.5, localSec)
        ctx.setStrokeColor(cgColor(217, 83, 79, 0.95 * mp))
        ctx.setLineWidth(3.2)
        ctx.beginPath()
        let steps = max(2, Int(150.0 * traceP))
        for s in 0...steps {
            let u = CGFloat(s) / 150.0
            let px = rx + u * gw
            let d = (u - 0.65) * 23.0
            let spike = exp(-d * d) * 245.0
            let wob = sin(u * 44.0 + localSec * 0.6) * 3.5
            let py = gy + 10.0 + max(0, wob) + spike
            if s == 0 { ctx.move(to: CGPoint(x: px, y: py)) } else { ctx.addLine(to: CGPoint(x: px, y: py)) }
        }
        ctx.strokePath()
        if localSec > 6.5 {
            let la = smoothStep(6.5, 8.5, localSec)
            drawText(ctx, peakLabel, x: rx + 330, y: gy + 282, size: 23, weight: .bold, color: colGold, alpha: la)
            drawText(ctx, subLabel, x: rx + 330, y: gy + 254, size: 17.5, weight: .regular, color: colIvory, alpha: la)
        }

    case let .serumBars(rows):
        for (i, row) in rows.enumerated() {
            let trig = 1.0 + CGFloat(i) * 3.2
            let rp = smoothStep(trig, trig + 2.4, localSec)
            let by = 745 - CGFloat(i) * 125
            drawText(ctx, row.0, x: rx, y: by + 38, size: 22, weight: .medium, color: colIvory, alpha: rp)
            ctx.setFillColor(row.3 ? cgColor(217, 83, 79, 0.88 * rp) : cgColor(74, 222, 128, 0.90 * rp))
            ctx.fill(CGRect(x: rx, y: by + 8, width: max(12.0, 760.0 * row.2 * rp), height: 20))
            drawText(ctx, row.1, x: rx, y: by - 20, size: 18.5, weight: .semibold, color: row.3 ? colCrimson : colFluorine, alpha: rp, mono: true)
        }

    case let .bondEnergy(showDecarb):
        if let mol = loadPreScaledImage("act04_02_pfos_3d_structure") {
            drawImageAspectFit(ctx, mol, in: CGRect(x: rx + 30, y: 650, width: 560, height: 215), zoom: 1.0 + sin(localSec * 0.4) * 0.02, alpha: mp)
        }
        let ep = smoothStep(2.0, 5.5, localSec)
        if showDecarb {
            drawText(ctx, "80°C – 120°C DMSO + NaOH Decarboxylation Cascade", x: rx, y: 590, size: 22, weight: .semibold, color: colGold, alpha: ep)
            let stages = [
                ("Step 1: Warm PFOA / GenX in DMSO + Sodium Hydroxide", colIvory),
                ("Step 2: Carboxylic Acid Head (-COO⁻) Snaps Off", colGold),
                ("Step 3: Domino Collapse → Safe Fluoride Ions (F⁻) + Formate", colFluorine)
            ]
            for (i, st) in stages.enumerated() {
                let sa = smoothStep(3.0 + CGFloat(i) * 3.0, 5.0 + CGFloat(i) * 3.0, localSec)
                let sy = 535 - CGFloat(i) * 58
                ctx.setFillColor(cgColor(74, 222, 128, 0.16 * sa))
                ctx.fill(CGRect(x: rx, y: sy - 10, width: 800, height: 42))
                drawText(ctx, st.0, x: rx + 14, y: sy, size: 18.5, weight: .medium, color: st.1, alpha: sa, mono: true)
            }
        } else {
            drawText(ctx, "Single Covalent Bond Dissociation Energy", x: rx, y: 590, size: 22, weight: .semibold, color: colGold, alpha: ep)
            let bonds: [(String, CGFloat, NSColor, CGColor)] = [
                ("C – C   347 kJ/mol  (Standard Carbon Spine)", 0.63, colWarmGray, cgColor(150, 145, 136, 0.78 * ep)),
                ("C – H   413 kJ/mol  (Hydrocarbon Bond)", 0.76, colIvory, cgColor(215, 210, 200, 0.85 * ep)),
                ("C – F   544 kJ/mol  (Organic Chemistry's Strongest)", 1.00, colFluorine, cgColor(74, 222, 128, 0.94 * ep))
            ]
            for (i, b) in bonds.enumerated() {
                let ry = 535 - CGFloat(i) * 56
                ctx.setFillColor(b.3)
                ctx.fill(CGRect(x: rx, y: ry, width: 720 * b.1 * ep, height: 15))
                drawText(ctx, b.0, x: rx, y: ry + 20, size: 17.5, weight: .medium, color: b.2, alpha: ep, mono: true)
            }
        }

    case let .schematic(title, steps):
        drawText(ctx, title, x: rx, y: 815, size: 23, weight: .semibold, color: colGold, alpha: mp)
        for (i, st) in steps.enumerated() {
            let trig = 1.2 + CGFloat(i) * 3.5
            let sp = smoothStep(trig, trig + 2.0, localSec)
            let sy = 710 - CGFloat(i) * 125
            ctx.setStrokeColor(cgColor(229, 201, 123, 0.42 * sp))
            ctx.setFillColor(cgColor(28, 24, 19, 0.78 * sp))
            let box = CGRect(x: rx, y: sy, width: 810, height: 94)
            ctx.fill(box)
            ctx.setLineWidth(1.4)
            ctx.stroke(box)
            drawText(ctx, st.0, x: rx + 20, y: sy + 52, size: 21, weight: .semibold, color: colIvory, alpha: sp)
            drawText(ctx, st.1, x: rx + 20, y: sy + 20, size: 17.5, weight: .regular, color: colWarmGray, alpha: sp)
        }

    case let .thresholdCurve(title, thresholdLabel, items):
        drawText(ctx, title, x: rx, y: 815, size: 23, weight: .semibold, color: colGold, alpha: mp)
        drawText(ctx, thresholdLabel, x: rx, y: 782, size: 17.5, weight: .medium, color: colCrimson, alpha: mp, mono: true)
        for (i, it) in items.enumerated() {
            let trig = 1.5 + CGFloat(i) * 3.4
            let ip = smoothStep(trig, trig + 2.2, localSec)
            let iy = 675 - CGFloat(i) * 115
            drawText(ctx, it.0, x: rx, y: iy + 32, size: 19.5, weight: .medium, color: colIvory, alpha: ip)
            ctx.setFillColor(it.2 ? cgColor(217, 83, 79, 0.88 * ip) : cgColor(229, 201, 123, 0.82 * ip))
            ctx.fill(CGRect(x: rx, y: iy + 4, width: 760 * it.1 * ip, height: 18))
        }

    case let .memoCard(header, subject, line1A, line1B, line2A, line2B, footer):
        ctx.saveGState()
        let docRect = CGRect(x: rx - 10, y: 390, width: 840, height: 465)
        ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: cgColor(0, 0, 0, 0.72 * mp))
        ctx.setFillColor(cgColor(238, 231, 213, mp))
        ctx.fill(docRect)
        ctx.restoreGState()

        let mx = rx + 18
        drawText(ctx, header, x: mx, y: 812, size: 16, weight: .bold, color: nsColor(145, 32, 32), alpha: mp, mono: true)
        drawText(ctx, subject, x: mx, y: 782, size: 14.5, weight: .semibold, color: nsColor(45, 40, 35), alpha: mp, mono: true)

        let h1 = smoothStep(2.5, 5.5, localSec)
        if h1 > 0 {
            ctx.setFillColor(cgColor(217, 83, 79, 0.28 * h1))
            ctx.fill(CGRect(x: mx - 6, y: 672, width: 785 * h1, height: 64))
        }
        drawText(ctx, line1A, x: mx, y: 710, size: 15.5, weight: .bold, color: nsColor(28, 25, 22), alpha: mp, mono: true)
        drawText(ctx, line1B, x: mx, y: 684, size: 15, weight: .medium, color: nsColor(40, 36, 30), alpha: mp, mono: true)

        let h2 = smoothStep(7.5, 11.0, localSec)
        if h2 > 0 {
            ctx.setFillColor(cgColor(229, 175, 55, 0.36 * h2))
            ctx.fill(CGRect(x: mx - 6, y: 552, width: 785 * h2, height: 64))
        }
        drawText(ctx, line2A, x: mx, y: 590, size: 15.5, weight: .bold, color: nsColor(28, 25, 22), alpha: mp, mono: true)
        drawText(ctx, line2B, x: mx, y: 564, size: 15, weight: .medium, color: nsColor(40, 36, 30), alpha: mp, mono: true)
        drawText(ctx, footer, x: mx, y: 435, size: 14.5, weight: .bold, color: nsColor(145, 30, 30), alpha: smoothStep(11.0, 13.5, localSec), mono: true)

    case let .riverMap(riverName, nodes):
        drawText(ctx, riverName, x: rx, y: 825, size: 22, weight: .semibold, color: colGold, alpha: mp)
        let pts = [
            CGPoint(x: rx + 760, y: 765),
            CGPoint(x: rx + 530, y: 685),
            CGPoint(x: rx + 310, y: 575),
            CGPoint(x: rx + 90,  y: 465)
        ]
        ctx.saveGState()
        ctx.setStrokeColor(cgColor(242, 239, 233, 0.45 * mp))
        ctx.setLineWidth(11.0)
        ctx.setLineCap(.round)
        ctx.beginPath()
        for (i, p) in pts.enumerated() { if i == 0 { ctx.move(to: p) } else { ctx.addLine(to: p) } }
        ctx.strokePath()

        let plume = smoothStep(1.5, 9.0, localSec)
        ctx.setStrokeColor(cgColor(217, 83, 79, 0.88 * mp))
        ctx.setLineWidth(6.5)
        ctx.beginPath()
        ctx.move(to: pts[0])
        for i in 1..<pts.count {
            let segT = max(0.0, min(1.0, plume * CGFloat(pts.count - 1) - CGFloat(i - 1)))
            if segT > 0 {
                let nx = pts[i - 1].x + (pts[i].x - pts[i - 1].x) * segT
                let ny = pts[i - 1].y + (pts[i].y - pts[i - 1].y) * segT
                ctx.addLine(to: CGPoint(x: nx, y: ny))
            }
        }
        ctx.strokePath()
        ctx.restoreGState()

        for (i, nd) in nodes.prefix(3).enumerated() {
            let na = smoothStep(1.5 + CGFloat(i) * 2.8, 3.2 + CGFloat(i) * 2.8, localSec)
            let pt = pts[i + 1]
            ctx.setFillColor(cgColor(229, 201, 123, na))
            ctx.fillEllipse(in: CGRect(x: pt.x - 7, y: pt.y - 7, width: 14, height: 14))
            drawText(ctx, nd.0, x: pt.x + 18, y: pt.y + 6, size: 20.5, weight: .semibold, color: colGold, alpha: na)
            drawText(ctx, nd.1, x: pt.x + 18, y: pt.y - 17, size: 16.5, weight: .regular, color: colIvory, alpha: na)
        }

    case let .diseaseMatrix(showVerdicts):
        drawText(ctx, "C8 Science Panel Verdict (69,030 Residents · 6 Confirmed Diseases)", x: rx, y: 825, size: 21, weight: .semibold, color: colGold, alpha: mp)
        let diseases = [
            "1. Kidney Cancer  [PROBABLE LINK CONFIRMED]",
            "2. Testicular Cancer  [PROBABLE LINK CONFIRMED]",
            "3. Ulcerative Colitis  [PROBABLE LINK CONFIRMED]",
            "4. Thyroid Disease  [PROBABLE LINK CONFIRMED]",
            "5. Pregnancy-Induced Hypertension / Preeclampsia",
            "6. Diagnosed High Cholesterol (Hypercholesterolemia)"
        ]
        for (i, d) in diseases.enumerated() {
            let da = smoothStep(0.8 + CGFloat(i) * 1.3, 2.0 + CGFloat(i) * 1.3, localSec)
            let dy = 768 - CGFloat(i) * 46
            ctx.setFillColor(cgColor(217, 83, 79, 0.20 * da))
            ctx.fill(CGRect(x: rx, y: dy - 8, width: 800, height: 36))
            drawText(ctx, d, x: rx + 14, y: dy, size: 17.5, weight: .medium, color: colIvory, alpha: da, mono: true)
        }
        if showVerdicts {
            let va = smoothStep(10.0, 13.0, localSec)
            drawText(ctx, "FEB 2017 GLOBAL SURRENDER: $670.7 MILLION SETTLEMENT (3,535 VICTIMS)", x: rx, y: 445, size: 18.5, weight: .bold, color: colGold, alpha: va, mono: true)
        }

    case let .kidneyLoop(showPlasmaTrial):
        if showPlasmaTrial {
            drawText(ctx, "2022 Australian Firefighter Clinical Trial (JAMA Network Open)", x: rx, y: 815, size: 21.5, weight: .semibold, color: colGold, alpha: mp)
            let arms: [(String, String, CGFloat, CGColor)] = [
                ("Control Group (Observation Only)", "0% PFAS Change", 0.05, cgColor(150, 145, 136, 0.8 * mp)),
                ("Whole-Blood Donation (Every 12 Weeks)", "-10% Serum PFOS Reduction", 0.34, cgColor(229, 201, 123, 0.88 * mp)),
                ("Plasma Donation (Every 6 Weeks · 12 Mos)", "-30% Serum PFAS Reduction!", 0.94, cgColor(74, 222, 128, 0.92 * mp))
            ]
            for (i, a) in arms.enumerated() {
                let ap = smoothStep(1.5 + CGFloat(i) * 3.0, 3.8 + CGFloat(i) * 3.0, localSec)
                let ay = 710 - CGFloat(i) * 115
                drawText(ctx, a.0, x: rx, y: ay + 34, size: 20, weight: .medium, color: colIvory, alpha: ap)
                ctx.setFillColor(a.3)
                ctx.fill(CGRect(x: rx, y: ay + 6, width: 740 * a.2 * ap, height: 18))
                drawText(ctx, a.1, x: rx, y: ay - 19, size: 18, weight: .semibold, color: colFluorine, alpha: ap, mono: true)
            }
        } else {
            drawText(ctx, "Why Humans Trap PFAS for Years: The OAT4 Kidney Loop", x: rx, y: 815, size: 22, weight: .semibold, color: colGold, alpha: mp)
            let loopBox = CGRect(x: rx + 40, y: 470, width: 720, height: 290)
            ctx.setStrokeColor(cgColor(229, 201, 123, 0.45 * mp))
            ctx.setLineWidth(2.5)
            ctx.stroke(loopBox)
            drawText(ctx, "BLOODSTREAM (Bound to Human Serum Albumin)", x: rx + 70, y: 715, size: 19, weight: .semibold, color: colIvory, alpha: mp)
            drawText(ctx, "↓  Glomerular Filtration into Proximal Renal Tubule", x: rx + 70, y: 650, size: 17.5, weight: .regular, color: colWarmGray, alpha: smoothStep(2.0, 4.0, localSec))
            drawText(ctx, "↺  OAT4 Transporter Mistakes PFOA for Fatty Acid", x: rx + 70, y: 580, size: 19.5, weight: .bold, color: colCrimson, alpha: smoothStep(4.5, 7.0, localSec))
            drawText(ctx, "↑  Actively Pumped OUT of Urine & BACK Into Blood!", x: rx + 70, y: 515, size: 19, weight: .semibold, color: colGold, alpha: smoothStep(7.5, 10.0, localSec))
        }

    case let .planetaryScale(showEPALimit):
        let cp = smoothStep(1.2, 5.5, localSec)
        let baseLine: CGFloat = 450
        ctx.setFillColor(cgColor(229, 201, 123, 0.95 * cp))
        ctx.fill(CGRect(x: rx + 20, y: baseLine, width: 140, height: 6))
        drawText(ctx, "$4 Billion / yr", x: rx + 20, y: baseLine + 22, size: 23, weight: .bold, color: colGold, alpha: cp)
        drawText(ctx, "Top 12 PFAS Makers' Profit", x: rx + 20, y: baseLine - 26, size: 16.5, weight: .regular, color: colWarmGray, alpha: cp)

        let colH = 385.0 * cp
        ctx.setFillColor(cgColor(217, 83, 79, 0.88 * cp))
        ctx.fill(CGRect(x: rx + 340, y: baseLine, width: 165, height: colH))
        drawText(ctx, "$17.5 Trillion / yr", x: rx + 340, y: baseLine + colH + 18, size: 28, weight: .bold, color: colCrimson, alpha: cp)
        drawText(ctx, "Global Societal Health & Water Cost (1 : 4,375)", x: rx + 340, y: baseLine - 26, size: 16.5, weight: .regular, color: colWarmGray, alpha: cp)

        if showEPALimit {
            let ea = smoothStep(7.0, 10.0, localSec)
            drawText(ctx, "U.S. EPA FINAL RULE (APRIL 2024): 4.0 PARTS PER TRILLION MCL", x: rx + 20, y: 385, size: 18.5, weight: .bold, color: colFluorine, alpha: ea, mono: true)
        }
    }
}

// ============================================================================
// MAIN PER-ACT RENDER LOOP
// ============================================================================
let jsonData = try Data(contentsOf: URL(fileURLWithPath: timingsPath))
let payload = try JSONDecoder().decode(TimingsPayload.self, from: jsonData)
let totalDocSec = payload.total_duration_sec

let actChunks = payload.chunks.filter { $0.act == targetAct }.sorted { $0.part < $1.part }
guard let firstChunk = actChunks.first, let lastChunk = actChunks.last else {
    fatalError("No chunks in timings.json for Act \(targetAct)")
}

let actStartSec = firstChunk.visual_start_sec
let actEndSec   = lastChunk.visual_end_sec
let actDurSec   = actEndSec - actStartSec
let startFrameGlobal = Int(round(actStartSec * Double(FPS)))
let endFrameGlobal   = Int(round(actEndSec * Double(FPS)))
let actTotalFrames   = endFrameGlobal - startFrameGlobal

print(String(format: "[Act %02d] Pre-caching canvas & assets (%.1fs -> %.1fs, %d frames)...", targetAct, actStartSec, actEndSec, actTotalFrames))
let baseCanvasImg = buildPreCachedBaseCanvas()
let vignetteImg   = buildPreCachedVignette()

// Preload images & B-roll readers for the 3 chunks in this Act
var brollMap: [String: LoopingBRoll] = [:]
for ch in actChunks {
    if let sp = SPECS[ch.id] {
        _ = loadPreScaledImage(sp.imgA)
        _ = loadPreScaledImage(sp.imgB)
        brollMap[ch.id] = LoopingBRoll(filename: sp.brollFile, startOffset: sp.brollOffset)
    }
}
_ = loadPreScaledImage("act04_02_pfos_3d_structure")

try? FileManager.default.removeItem(atPath: outPath)
let writer = try AVAssetWriter(outputURL: URL(fileURLWithPath: outPath), fileType: .mp4)
let videoSettings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: W,
    AVVideoHeightKey: H,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 10_500_000,
        AVVideoMaxKeyFrameIntervalKey: 60,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
writerInput.expectsMediaDataInRealTime = false

let adaptor = AVAssetWriterInputPixelBufferAdaptor(
    assetWriterInput: writerInput,
    sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
        kCVPixelBufferWidthKey as String: W,
        kCVPixelBufferHeightKey as String: H,
        kCVPixelBufferCGImageCompatibilityKey as String: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
    ]
)
writer.add(writerInput)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

let fullRect = CGRect(x: 0, y: 0, width: W, height: H)
let t0 = Date()

for localFrame in 0..<actTotalFrames {
    autoreleasepool {
        while !writerInput.isReadyForMoreMediaData {
            Thread.sleep(forTimeInterval: 0.001)
        }
        guard let pool = adaptor.pixelBufferPool else { return }
        var pbOut: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pbOut)
        guard let pb = pbOut else { return }

        let globalSec = Double(startFrameGlobal + localFrame) / Double(FPS)
        // Find active chunk
        let ch = actChunks.last(where: { globalSec >= $0.visual_start_sec }) ?? firstChunk
        guard let spec = SPECS[ch.id] else { return }

        let segLen = max(1.0, ch.visual_end_sec - ch.visual_start_sec)
        let localSec = CGFloat(max(0.0, globalSec - ch.visual_start_sec))
        let segProg = min(1.0, localSec / CGFloat(segLen))

        CVPixelBufferLockBaseAddress(pb, [])
        if let base = CVPixelBufferGetBaseAddress(pb),
           let ctx = CGContext(data: base, width: W, height: H, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: rgbSpace, bitmapInfo: bitmapInfo) {

            // Plane 0: Blit pre-cached dark sepia canvas + architectural grid
            ctx.draw(baseCanvasImg, in: fullRect)

            // Plane 1: Live Archival MP4 B-Roll backdrop (desaturated sepia tint)
            if let bg = brollMap[ch.id]?.nextFrame() {
                drawImageAspectFill(ctx, bg, in: fullRect, zoom: 1.01 + segProg * 0.05, alpha: 0.27, desaturateOverlay: true)
            }

            // Plane 2: Dual 2.5D Parallax Archival Photo Cards (cross-evolving mid-segment)
            let fadeInSeg  = smoothStep(0.0, 1.1, localSec)
            let fadeOutSeg = smoothStep(0.0, 0.9, CGFloat(ch.visual_end_sec - globalSec))
            let masterAlpha = min(fadeInSeg, fadeOutSeg)

            let switchB = smoothStep(0.46, 0.56, segProg)
            if switchB < 0.99 {
                drawArchivalCard(
                    ctx,
                    image: loadPreScaledImage(spec.imgA),
                    center: CGPoint(x: 495, y: 560 + segProg * 22.0),
                    size: CGSize(width: 720, height: 485),
                    angleDeg: -1.8 + segProg * 1.1,
                    zoom: 1.01 + segProg * 0.08,
                    alpha: masterAlpha * (1.0 - switchB),
                    stamp: spec.stampA
                )
            }
            if switchB > 0.01 {
                drawArchivalCard(
                    ctx,
                    image: loadPreScaledImage(spec.imgB),
                    center: CGPoint(x: 505, y: 575 - (segProg - 0.5) * 22.0),
                    size: CGSize(width: 720, height: 485),
                    angleDeg: 1.6 - (segProg - 0.5) * 1.2,
                    zoom: 1.01 + (segProg - 0.45) * 0.08,
                    alpha: masterAlpha * switchB,
                    stamp: spec.stampB
                )
            }

            // Plane 3: Right-Canvas Scientific / Legal / Map Motion Module
            drawModule(ctx, module: spec.module, segProgress: segProg * masterAlpha, localSec: localSec)

            // Plane 4: Sequential 3-Tier Bienac Academic Captions
            let beatCount = max(1, spec.beats.count)
            let rawBeatPos = segProg * CGFloat(beatCount)
            let bIdx = min(beatCount - 1, Int(rawBeatPos))
            let subBeat = rawBeatPos - CGFloat(bIdx)
            let beatAlpha = min(smoothStep(0.0, 0.12, subBeat), smoothStep(0.0, 0.10, 1.0 - subBeat)) * masterAlpha
            drawBienacCaption(ctx, beat: spec.beats[bIdx], x: 985, y: 245, alpha: beatAlpha)

            // Plane 5: Pre-cached 4-corner cinema vignette + Lu watermark + Top-Right U-Bracket Global Timeline
            ctx.draw(vignetteImg, in: fullRect)

            let bx: CGFloat = 1380, by: CGFloat = 1018, bw: CGFloat = 460
            ctx.setStrokeColor(cgColor(229, 201, 123, 0.38))
            ctx.setLineWidth(1.5)
            ctx.move(to: CGPoint(x: bx, y: by + 7))
            ctx.addLine(to: CGPoint(x: bx, y: by))
            ctx.addLine(to: CGPoint(x: bx + bw, y: by))
            ctx.addLine(to: CGPoint(x: bx + bw, y: by + 7))
            ctx.strokePath()

            let gProg = CGFloat(min(1.0, globalSec / max(1.0, totalDocSec)))
            ctx.setFillColor(cgColor(229, 201, 123, 0.75))
            ctx.fill(CGRect(x: bx + 3, y: by + 3, width: (bw - 6) * gProg, height: 3.5))

            let headerStr = "\(spec.chapterBanner) · \(formatMMSS(globalSec)) / \(formatMMSS(totalDocSec))"
            drawText(ctx, headerStr, x: bx + bw, y: by + 13, size: 13.5, weight: .medium, color: colWarmGray, alpha: 0.76, mono: true, alignRight: true)
        }
        CVPixelBufferUnlockBaseAddress(pb, [])

        let pts = CMTime(value: CMTimeValue(localFrame), timescale: FPS)
        adaptor.append(pb, withPresentationTime: pts)
    }

    if localFrame > 0 && localFrame % 3000 == 0 {
        let elapsed = Date().timeIntervalSince(t0)
        print(String(format: "[Act %02d] %d / %d frames (%.1f fps)", targetAct, localFrame, actTotalFrames, Double(localFrame) / max(0.1, elapsed)))
    }
}

writerInput.markAsFinished()
let sem = DispatchSemaphore(value: 0)
writer.finishWriting { sem.signal() }
sem.wait()

let totalElapsed = Date().timeIntervalSince(t0)
print(String(format: "[Act %02d DONE] Wrote %d frames in %.1fs (%.1f fps) -> %@", targetAct, actTotalFrames, totalElapsed, Double(actTotalFrames) / max(0.1, totalElapsed), outPath))
