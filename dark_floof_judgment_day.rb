require "securerandom"
require "json"

# =========================
# CONSTANTS
# =========================

BASE_SPEED = {
  player:       10,
  witness:       9,
  bailiff:      10,
  prosecutor:   11,
  jury:          8,
  institution:   6,
  floor_boss:   12,
  follower:     10
}

FLOORS = [
  { name: "The Lobby",            desc: "The courthouse has been waiting for you specifically.",       theme: :lobby },
  { name: "The Holding Corridor", desc: "The halls outside the courtrooms. The doors are all locked.", theme: :corridor },
  { name: "The Courtroom",        desc: "The room was built for this. Not justice. This.",             theme: :courtroom },
  { name: "The Deliberation",     desc: "The jury went in. The jury has not come back.",               theme: :deliberation }
]

ROOM_NAMES = {
  lobby: [
    "The Entrance Hall",        "The Security Checkpoint",  "The Information Desk",
    "The Waiting Area",         "The Metal Detector",       "The Clerk's Window",
    "The Lost Property Office", "The Elevator Bank",        "The Building Directory"
  ],
  corridor: [
    "Corridor C",               "Corridor C (Again)",       "The Stairwell",
    "The Copier Room",          "Room 114 (Sealed)",        "The Evidence Locker",
    "The Bathroom (No Water)",  "The Filing Room",          "The Vending Machine Alcove"
  ],
  courtroom: [
    "Courtroom 7",              "The Witness Box",          "The Jury Box (Empty)",
    "The Bench",                "Counsel Table",            "The Stenographer's Corner",
    "The Evidence Table",       "The Viewing Gallery",      "The Side Chamber"
  ],
  deliberation: [
    "Deliberation Room A",      "The Deliberation Annex",   "The Verdict Corridor",
    "The Foreman's Seat",       "The Decision Room",        "The Final Recess",
    "The Sentence Chamber",     "The Exit That Doesn't Work", "The Last Room"
  ]
}

ROOM_DESCS = {
  lobby: [
    "The security guard's chair is empty. The metal detector is still beeping.",
    "The building directory has your name on it. It didn't yesterday.",
    "Fluorescent lights that hum at a frequency you feel in your back teeth.",
    "The revolving door moves slightly on its own. There is no wind.",
    "The clock above the information desk shows a time that hasn't happened yet.",
    "Someone is sitting in the waiting area. When you look directly at them, they aren't.",
    "The floor is polished to a shine that reflects nothing correctly."
  ],
  corridor: [
    "The carpet has a pattern that repeats. You counted. It shouldn't.",
    "Every door in this hallway is labeled Room 114. They cannot all be Room 114.",
    "The copier is running. It is printing something. You don't want to see what.",
    "Evidence locker 7-C is open. There's a photo inside. You recognize the client.",
    "The hallway is slightly longer than it was when you entered it.",
    "The bathroom has a sign: OUT OF ORDER. It has always said OUT OF ORDER.",
    "A vending machine hums. The items inside are not food. They are not labeled."
  ],
  courtroom: [
    "The gallery is full. You don't remember anyone walking in.",
    "The stenographer is typing. No one has spoken.",
    "The evidence table has been set for a case that hasn't been filed yet.",
    "The defendant's chair has been moved. The client is not in it.",
    "The witness box is empty. The microphone is on. Someone is breathing into it.",
    "The jury box has twelve chairs. Thirteen of them are occupied.",
    "The judge's gavel has left a mark in the bench. It is very deep for one use."
  ],
  deliberation: [
    "The deliberation room smells like a decision that was made a long time ago.",
    "The verdict form is already filled out. The ink is dry.",
    "There is food on the table. No one ordered it. No one is eating it.",
    "The foreman's seat faces away from everything else.",
    "The exit door has a sign that says EXIT. The door does not open.",
    "Someone left a note on the table. It reads: WE ALREADY KNEW.",
    "The room is getting smaller. You are not imagining this."
  ]
}

ROOM_LORE = [
  "The case number in the filing matches a case from 1987. That case never concluded. The defendant's name in the 1987 filing is yours.",
  "The judge has been presiding since before the building existed. The plaque confirms this. The plaque also lists tomorrow's date as the day of your verdict.",
  "You find a transcript of today's proceedings. Today has not happened yet. You recognise every word.",
  "An exhibit tag reads: YOUR FEAR. The evidence bag is full. The bag is sealed with your pawprint.",
  "The jury selection notes list twelve jurors. The twelfth name is yours. The juror number beside it is crossed out and replaced with DEFENDANT.",
  "The prosecution's opening statement is already framed on the wall. It ends with your name.",
  "The defendant's chair has claw marks in it. New ones. The same depth as yours.",
  "A case file labeled COMMONWEALTH v. [YOUR NAME]. It predates your birth. The charge is: existing without permission.",
  "The court reporter's tape, unspooled across the floor. You read the end: GUILTY. Below that, in smaller type: ALWAYS.",
  "A note in the evidence locker: 'The counsel knows something. The counsel has always known. That is why the building picked them.'",
  "The law books on the shelf are all the same volume. The title is your name. You open one. It is about today.",
  "Engraved into the underside of Counsel's table: THERE IS NO ACQUITTAL HERE. Below that, in fresher scratches: BUT YOU KNEW THAT.",
  "The bailiff's log lists a case identical to this one. Filed 14 times. Verdict the same. The defense counsel's name changes each time. This time it is yours.",
  "The fluorescent light above the defendant's chair flickers. The others do not. It has been flickering since before you entered.",
  "You find a photo of the courtroom. It is empty. The timestamp is right now. Your shadow is in it."
]

DREAD_DESCS = [
  nil,
  "(Something in the ventilation is breathing. It knows the room number.)",
  "(The clock has stopped. It stopped when you entered. It has been watching you since.)",
  "(The gallery is closer than it was. The benches have moved. No one moved them.)",
  "(You can hear the verdict being read in the room above. The trial hasn't ended. The verdict has already been reached.)",
  "(The building has made its decision. It is waiting for you to understand that you already knew.)"
]

BOSS_PASSIVE_LINES = [
  "does not attack. It reads from the record. It reads your name in places you did not put it.",
  "says nothing. The silence is a sentence.",
  "looks at you. Just looks. The looking is the worst thing that has happened in this room.",
  "produces a document. Your name is on it. The date predates your birth.",
  "recites something. You recognize it. It is a description of this moment, written before it happened.",
  "turns toward the gallery. The gallery turns toward you.",
  "does not move. Its patience is a physical presence. It fills the room. There is no space left for you.",
  "gestures toward the door. The door is not there anymore.",
  "adjusts its glasses. It has no glasses. It adjusts them anyway."
]

FLOOR_BOSS_NAMES = [
  "The Security System",
  "The Court Reporter",
  "The Honorable Judge Harwick",
  "The Verdict"
]

FLOOR_BOSS_DESCS = [
  "It was installed to keep people out. It has learned to keep people in.",
  "It has been transcribing this case since before you arrived. It will transcribe the ending.",
  "The judge has heard every argument. The judge has already decided.",
  "The verdict is not a person. It is a weight. It has been building since the first charge."
]

FLOOR_BOSS_LINES = [
  ["ACCESS DENIED.", "REMAIN WHERE YOU ARE.", "SCANNING. SCANNING. SCANNING."],
  ["Let the record reflect.", "The defendant will be held in contempt.", "These proceedings will continue. They always continue."],
  ["I have presided over seven thousand cases. This one is different. It is the same.", "OVERRULED.", "The court finds you in contempt of a reality you are no longer equipped to contest."],
  ["We have reached a verdict.", "We have always had a verdict.", "The client always knew. That is the crime. Not the vase. Knowing."]
]

ENEMY_POOL = {
  lobby: [
    { name: "The Security Guard",    hp: [14,22], atk: [5,8],  def: [2,4], desc: "Has not blinked in forty minutes." },
    { name: "The Metal Detector",    hp: [18,26], atk: [6,9],  def: [4,6], desc: "It keeps beeping. Nothing is setting it off." },
    { name: "The Information Clerk", hp: [12,18], atk: [4,7],  def: [1,3], desc: "Tells you your case is in Room 114. There is no Room 114." },
    { name: "The Revolving Door",    hp: [16,24], atk: [5,8],  def: [3,5], desc: "Has not let anyone leave today." }
  ],
  corridor: [
    { name: "The Bailiff",           hp: [16,24], atk: [6,9],  def: [3,5], desc: "Escorts people to rooms they didn't agree to go to." },
    { name: "The Filing Cabinet",    hp: [20,28], atk: [5,8],  def: [5,7], desc: "Full of cases that were closed. It opened anyway." },
    { name: "The Copier",            hp: [14,20], atk: [4,7],  def: [4,6], desc: "Printing something. Has been printing for three hours." },
    { name: "The Evidence Locker",   hp: [18,26], atk: [7,10], def: [3,5], desc: "Contains things that should not have been kept." }
  ],
  courtroom: [
    { name: "The Prosecution",       hp: [18,26], atk: [7,10], def: [2,4], desc: "Has a case file so large it functions as a weapon." },
    { name: "The Witness",           hp: [12,18], atk: [5,8],  def: [1,3], desc: "Saw something. Will not stop talking about it." },
    { name: "The Expert",            hp: [16,24], atk: [6,9],  def: [2,4], desc: "Has a PhD in what happened. Was waiting for this." },
    { name: "The Gallery",           hp: [20,28], atk: [5,8],  def: [2,4], desc: "Fourteen people watching. None were there when you walked in." }
  ],
  deliberation: [
    { name: "Juror No. 7",           hp: [14,20], atk: [5,8],  def: [2,4], desc: "Decided before the trial started. Has been patient." },
    { name: "The Foreman",           hp: [18,26], atk: [7,10], def: [3,5], desc: "Holds the verdict form like it is something sacred." },
    { name: "The Alternate",         hp: [10,16], atk: [4,7],  def: [1,3], desc: "Was not supposed to be empaneled. Has always been here." },
    { name: "The Verdict Form",      hp: [16,22], atk: [8,11], def: [2,4], desc: "Already filled out. Arguing with it is the point." }
  ]
}

# =========================
# FOLLOWERS
# Discovered in random rooms. They join and fight.
# Each has a name, a line when found, combat behavior, and a gun they carry.
# =========================

FOLLOWER_TEMPLATES = [
  {
    id:          :the_paralegal,
    name:        "The Paralegal",
    found_desc:  "Someone is sitting on the floor in the corridor, surrounded by case files.",
    found_line:  "\"I've been in this building for three days. The exits keep moving.\"\n\"I'll come with you. I have nowhere else to go.\"",
    role:        :support,
    hp:          28,
    atk:         6,
    defense:     5,
    speed:       BASE_SPEED[:follower],
    skills:      [:motion_to_suppress, :procedural_block],
    limit_name:  "MOTION TO COMPEL",
    limit_desc:  "Forces the opposition to reveal everything. Lowers all enemy stats.",
    gun_name:    "Clerk's Revolver",
    gun_desc:    "Found in the lost and found. Someone filed it as evidence. Then lost it again.",
    gun_dmg_min: 8,
    gun_dmg_max: 14,
    gun_cost:    1
  },
  {
    id:          :the_detective,
    name:        "The Detective",
    found_desc:  "A figure leans against the evidence locker. They have been here before.",
    found_line:  "\"I was supposed to testify against your client.\"\n\"I changed my mind when I saw what this building does to people.\"\n\"I'm coming with you.\"",
    role:        :dps,
    hp:          32,
    atk:         9,
    defense:     3,
    speed:       BASE_SPEED[:follower] + 1,
    skills:      [:aggressive_cross, :find_the_crack],
    limit_name:  "MATERIAL WITNESS",
    limit_desc:  "Testifies to something the building cannot refute. Massive single-target damage.",
    gun_name:    "Service Pistol",
    gun_desc:    "Standard issue. The detective never turned it in when they stopped being standard issue.",
    gun_dmg_min: 12,
    gun_dmg_max: 20,
    gun_cost:    1
  },
  {
    id:          :the_juror,
    name:        "Juror No. 4",
    found_desc:  "One of them is standing in the hallway. They look at you differently than the others.",
    found_line:  "\"I asked to be excused on day one. They said the building wouldn't allow it.\"\n\"I've been watching. I have questions.\"\n\"Let me help.\"",
    role:        :tank,
    hp:          38,
    atk:         5,
    defense:     8,
    speed:       BASE_SPEED[:follower] - 1,
    skills:      [:procedural_block, :strike_from_record],
    limit_name:  "REASONABLE DOUBT",
    limit_desc:  "Introduces doubt so total the enemy cannot act for two turns.",
    gun_name:    "Bailiff's Shotgun",
    gun_desc:    "The bailiff left it in the jury room. No one has explained why the bailiff had it.",
    gun_dmg_min: 14,
    gun_dmg_max: 24,
    gun_cost:    2
  },
  {
    id:          :the_stenographer,
    name:        "The Stenographer",
    found_desc:  "The stenographer is still at their machine. The machine is not connected to anything.",
    found_line:  "\"I've transcribed every word in this building for eleven years.\"\n\"I know things I was not supposed to remember.\"\n\"I'll tell you. But you have to take me with you.\"",
    role:        :mage,
    hp:          24,
    atk:         8,
    defense:     3,
    speed:       BASE_SPEED[:follower] + 2,
    skills:      [:exhibit_suppressed, :aggressive_cross],
    limit_name:  "READ BACK THE RECORD",
    limit_desc:  "Every hostile thing said in this building read back at once. AoE dread reduction and damage.",
    gun_name:    "Compact Pistol",
    gun_desc:    "Small. Fits under the steno machine. Has been there for years. For what, exactly.",
    gun_dmg_min: 9,
    gun_dmg_max: 16,
    gun_cost:    1
  },
  {
    id:          :the_janitor,
    name:        "The Janitor",
    found_desc:  "Someone is mopping a floor that cannot be cleaned. They have been mopping it for a very long time.",
    found_line:  "\"I've seen everything that happens in this building.\"\n\"Nobody looks at the janitor.\"\n\"I know where they keep the guns.\"",
    role:        :dps,
    hp:          30,
    atk:         10,
    defense:     4,
    speed:       BASE_SPEED[:follower],
    skills:      [:aggressive_cross, :find_the_crack],
    limit_name:  "I KNOW WHAT YOU DID",
    limit_desc:  "The janitor has seen everything. The enemy loses all defense and cannot act.",
    gun_name:    "Maintenance Rifle",
    gun_desc:    "Found behind a false panel in the utility room. The building did not want anyone to find it.",
    gun_dmg_min: 15,
    gun_dmg_max: 26,
    gun_cost:    2
  }
]

# =========================
# GUNS
# Found in rooms, on follower joins, or bought.
# =========================

COURTHOUSE_GUNS = [
  {
    name:    "Clerk's Revolver",
    desc:    "Found in the lost and found. Someone filed it as evidence. Then lost it again.",
    dmg_min: 8,
    dmg_max: 14,
    cost:    1,
    effect:  nil
  },
  {
    name:    "Service Pistol",
    desc:    "Standard issue. Whoever owned it stopped being standard issue a long time ago.",
    dmg_min: 12,
    dmg_max: 20,
    cost:    1,
    effect:  nil
  },
  {
    name:    "Bailiff's Shotgun",
    desc:    "The bailiff left it somewhere it shouldn't be. No one has explained why the bailiff had it.",
    dmg_min: 14,
    dmg_max: 24,
    cost:    2,
    effect:  :suppress
  },
  {
    name:    "Compact Pistol",
    desc:    "Small. Has been in this building longer than most of the people in it.",
    dmg_min: 9,
    dmg_max: 16,
    cost:    1,
    effect:  nil
  },
  {
    name:    "Maintenance Rifle",
    desc:    "Found behind a false panel. The building did not want anyone to find it.",
    dmg_min: 15,
    dmg_max: 26,
    cost:    2,
    effect:  :pierce
  },
  {
    name:    "Judge's Cabinet Pistol",
    desc:    "Locked in the judge's private cabinet. The lock opened when you touched it. You did not touch it.",
    dmg_min: 18,
    dmg_max: 30,
    cost:    3,
    effect:  :suppress
  }
]

# =========================
# STRUCTS
# =========================

class Room
  attr_accessor :number, :name, :desc, :lore,
                :floor, :theme, :visited,
                :enemy, :npc, :flags,
                :is_boss_room, :has_follower, :has_gun

  def initialize(number:, name:, desc:, lore: nil, floor:, theme:, is_boss_room: false)
    @number       = number
    @name         = name
    @desc         = desc
    @lore         = lore
    @floor        = floor
    @theme        = theme
    @visited      = false
    @enemy        = nil
    @npc          = nil
    @flags        = {}
    @is_boss_room = is_boss_room
    @has_follower = nil   # follower template id or nil
    @has_gun      = nil   # gun name or nil
  end
end

class Enemy
  attr_accessor :name, :hp, :max_hp, :atk, :defense, :speed, :desc, :is_boss

  def initialize(name:, hp:, atk:, defense:, speed:, desc:, is_boss: false)
    @name    = name
    @hp      = hp
    @max_hp  = hp
    @atk     = atk
    @defense = defense
    @speed   = speed
    @desc    = desc
    @is_boss = is_boss
  end

  def alive?
    @hp > 0
  end
end

class PartyMember
  attr_accessor :id, :name, :role, :hp, :max_hp,
                :atk, :defense, :speed,
                :skills, :status_effects,
                :limit_ready, :limit_name, :limit_desc,
                :gun_name, :gun_desc, :gun_dmg_min, :gun_dmg_max, :gun_cost, :gun_shells

  def initialize(id:, name:, role:, hp:, atk:, defense:, speed:,
                 skills:, limit_name:, limit_desc:,
                 gun_name: nil, gun_desc: nil,
                 gun_dmg_min: 0, gun_dmg_max: 0, gun_cost: 1)
    @id             = id
    @name           = name
    @role           = role
    @hp             = hp
    @max_hp         = hp
    @atk            = atk
    @defense        = defense
    @speed          = speed
    @skills         = skills
    @status_effects = {}
    @limit_ready    = false
    @limit_name     = limit_name
    @limit_desc     = limit_desc
    @gun_name       = gun_name
    @gun_desc       = gun_desc
    @gun_dmg_min    = gun_dmg_min
    @gun_dmg_max    = gun_dmg_max
    @gun_cost       = gun_cost
    @gun_shells     = 0
  end

  def has_gun?
    !@gun_name.nil?
  end

  def alive?
    @hp > 0
  end
end

class Gun
  attr_accessor :name, :desc, :dmg_min, :dmg_max, :cost, :effect

  def initialize(name:, desc:, dmg_min:, dmg_max:, cost:, effect: nil)
    @name    = name
    @desc    = desc
    @dmg_min = dmg_min
    @dmg_max = dmg_max
    @cost    = cost
    @effect  = effect
  end
end

class Player
  attr_accessor :name, :husky_name,
                :hp, :max_hp, :atk, :defense, :speed,
                :scraps, :shells, :inventory,
                :status_effects, :dread,
                :current_room, :rooms_cleared,
                :party, :argument_style,
                :charges_dismissed, :charges_against,
                :equipped_gun, :followers_met

  def initialize(name, husky_name)
    @name        = name
    @husky_name  = husky_name

    @max_hp   = 45
    @hp       = @max_hp
    @atk      = 9
    @defense  = 4
    @speed    = BASE_SPEED[:player]

    @scraps         = 80
    @shells         = 0
    @inventory      = { medication: 3, motion: 0, evidence: 0 }
    @status_effects = {}
    @dread          = 0

    @current_room      = 0
    @rooms_cleared     = 0
    @party             = []
    @argument_style    = nil
    @charges_against   = []
    @charges_dismissed = 0
    @equipped_gun      = nil
    @followers_met     = []
  end

  def alive?
    @hp > 0
  end
end

# =========================
# GAME
# =========================

class Game
  def initialize
    @player  = nil
    @rooms   = []
    @running = true

    @difficulty     = :normal
    @damage_mult    = 1.0
    @dread_mult     = 1.0
    @encounter_rate = 0.75
  end

  def run
    content_warning
    title_screen
  end

  # =========================
  # UTIL
  # =========================

  def clear
    system("clear") || system("cls")
  end

  # =========================
  # CONTENT WARNING
  # =========================

  def content_warning
    clear
    puts "=" * 60
    puts "  CONTENT WARNING"
    puts "=" * 60
    puts ""
    puts "  darkfloof: judgment-day contains:"
    puts ""
    puts "   - Institutional horror"
    puts "   - An environment designed to produce a specific outcome"
    puts "   - A system that is not broken. It is working correctly."
    puts "   - Themes of inevitability, entrapment, and judgment"
    puts "   - Violence — procedural and otherwise"
    puts "   - Firearms used in a courthouse"
    puts "   - People who should have left a long time ago"
    puts "   - A protagonist who keeps going anyway"
    puts ""
    puts "  The courthouse does not want you to leave."
    puts "  That is not a metaphor."
    puts ""
    puts "  If something in this game sits wrong with you,"
    puts "  please know you don't have to carry it alone."
    puts ""
    puts "  Crisis line (US): 988 Suicide & Crisis Lifeline"
    puts "  Text: HOME to 741741 (Crisis Text Line)"
    puts "  International: findahelpline.com"
    puts ""
    puts "=" * 60
    puts ""
    puts "  Press Enter to continue, or type QUIT to leave."
    print "  > "
    ans = gets&.strip&.downcase
    if ans == "quit"
      puts "\n  The court records your withdrawal."
      puts "  The case proceeds without you."
      exit
    end
  end

  # =========================
  # TITLE SCREEN
  # =========================

  def title_screen
    clear
    puts <<~ART

    ██████╗  █████╗ ██████╗ ██╗  ██╗
    ██╔══██╗██╔══██╗██╔══██╗██║ ██╔╝
    ██║  ██║███████║██████╔╝█████╔╝
    ██║  ██║██╔══██║██╔══██╗██╔═██╗
    ██████╔╝██║  ██║██║  ██║██║  ██╗
    ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝

    D A R K F L O O F
    J U D G M E N T - D A Y

    ART

    puts "The trial began before the defense was assigned."
    puts "The courthouse has forty rooms and one exit."
    puts "The exit does not open from the inside.\n\n"

    puts "1. Enter the Building"
    puts "2. About"
    puts "3. Load"
    puts "4. Difficulty"
    puts "5. Leave (The Door is Still Unlocked)"
    print "> "

    case gets&.strip
    when "1" then be_assigned_the_case
    when "2" then show_about; title_screen
    when "3" then load_game
    when "4" then choose_difficulty; title_screen
    else @running = false
    end
  end

  def show_about
    clear
    puts "The brief arrived at 11pm."
    puts "Slid under the door. No return address."
    puts ""
    puts "Charges: destruction of property. Conduct unbecoming."
    puts "Something called Willful Indifference to Institutional Authority."
    puts "That last one isn't a real charge."
    puts "It is in this courthouse."
    puts ""
    puts "The defense counsel is a husky."
    puts "The building has noticed. The building does not like it."
    puts ""
    puts "The client has been here before."
    puts "The defendant's chair has claw marks in it."
    puts "No one has commented on them."
    puts ""
    puts "Forty rooms. Four floors."
    puts "People are trapped in this building."
    puts "Some of them will help you if you find them."
    puts "Some of them have guns."
    puts ""
    puts "Win. Or don't."
    puts "The court will proceed either way."
    puts "\n(Press Enter.)"
    gets
    sleep 10
  end

  def choose_difficulty
    clear
    puts "Difficulty:"
    puts "1. Lenient   — the building is still trying. It is still trying."
    puts "2. Normal"
    puts "3. Maximum   — the building has already decided"
    print "> "

    case gets&.strip
    when "1"
      @difficulty     = :lenient
      @encounter_rate = 0.50
      @damage_mult    = 0.75
      @dread_mult     = 0.6
    when "3"
      @difficulty     = :maximum
      @encounter_rate = 0.90
      @damage_mult    = 1.35
      @dread_mult     = 1.5
    else
      @difficulty     = :normal
      @encounter_rate = 0.75
      @damage_mult    = 1.0
      @dread_mult     = 1.0
    end
    puts "Difficulty: #{@difficulty.to_s.capitalize}."
    puts "(The courthouse does not change. Only your ability to endure it.)"
    puts "(Press Enter.)"
    gets
  end

  # =========================
  # CASE ASSIGNMENT
  # =========================

  CHARGES = [
    "Destruction of Property",
    "Willful Indifference to Institutional Authority",
    "Conspiriscy to Commit theft",
    "Premeditated Displacement of Human Beings",
    "Aggravated ... something idk",
    "Possession of Knowledge",
    "Being Somewhere No One Saw Them Go",
    "Making a Sound at 3am That Could Not Be Located",
    "Sitting on the Evidence Before It Could Be Filed",
    "Knowing. Just Knowing. Looking Like That and Knowing."
  ]

  def be_assigned_the_case
    clear
    puts "The intake desk has two fields."
    puts ""
    puts "COUNSEL NAME:"
    print "> "
    counsel_name = gets&.strip
    counsel_name = "Counsel" if counsel_name.nil? || counsel_name.empty?

    puts ""
    puts "The second field reads: YOUR NAME."
    puts "Below that, in small print:"
    puts "  \"The one arguing this case. The record requires a name.\""
    puts ""
    print "> "
    husky_name = gets&.strip
    husky_name = "the husky" if husky_name.nil? || husky_name.empty?

    @player = Player.new(counsel_name, husky_name)
    @player.charges_against = CHARGES.sample(4)

    clear
    puts "The case of COMMONWEALTH v. THE CLIENT."
    puts ""
    puts "Defense: #{@player.name}. Present at the table: #{@player.husky_name}."
    puts ""
    puts "The prosecution looks at #{@player.husky_name} for a long time."
    puts "They write something down. They do not say what."
    puts ""
    puts "Charges:"
    @player.charges_against.each_with_index { |c, i| puts "  #{i + 1}. #{c}" }
    puts ""
    puts "The arresting officer's notes read:"
    puts "  \"The subject was present. The subject was aware."
    puts "   The subject made eye contact."
    puts "   The subject did not look away.\""
    puts ""
    puts "How does #{@player.husky_name} intend to proceed?"
    puts "1. Aggressively   — attack the credibility of everything"
    puts "2. Defensively    — protect the client from the worst of it"
    puts "3. Quietly        — find the cracks in the building itself"
    print "> "

    case gets&.strip
    when "1"
      @player.argument_style = :aggressive
      @player.atk += 3
      puts ""
      puts "#{@player.husky_name} will fight every objection."
      puts "This building has seen that approach before. It has prepared."
      setup_co_counsel(:aggressive)
    when "2"
      @player.argument_style = :defensive
      @player.defense += 3
      puts ""
      puts "#{@player.husky_name} will absorb what comes."
      puts "The courthouse knows this. It will use it."
      setup_co_counsel(:defensive)
    else
      @player.argument_style = :quiet
      @player.speed += 2
      puts ""
      puts "#{@player.husky_name} will look for what the building doesn't want found."
      puts "The building has had this conversation before."
      setup_co_counsel(:quiet)
    end

    build_courthouse
    puts ""
    puts "\"Case:fl00f is now in session,\" the speaker announces."
    puts "#{@player.husky_name} did not hear a judge say that."
    puts "There is no speaker system in the lobby."
    puts ""
    puts "(Press Enter.)"
    gets
    main_loop
  end

  def setup_co_counsel(style)
    case style
    when :aggressive
      co = PartyMember.new(
        id:         :co_counsel,
        name:       "Second Chair Kael",
        role:       :dps,
        hp:         30,
        atk:        8,
        defense:    3,
        speed:      BASE_SPEED[:prosecutor],
        skills:     [:aggressive_cross, :strike_from_record],
        limit_name: "SUSTAINED. SUSTAINED. SUSTAINED.",
        limit_desc: "A barrage so relentless the opposition loses three turns. The judge looks tired.",
        gun_name:   "Service Pistol",
        gun_desc:   "Kael had it before entering the building. Did not explain why.",
        gun_dmg_min: 12, gun_dmg_max: 20, gun_cost: 1
      )
    when :defensive
      co = PartyMember.new(
        id:         :co_counsel,
        name:       "Second Chair Maren",
        role:       :support,
        hp:         34,
        atk:        5,
        defense:    7,
        speed:      BASE_SPEED[:prosecutor],
        skills:     [:procedural_block, :motion_to_suppress],
        limit_name: "THE RECORD WILL REFLECT",
        limit_desc: "Everything the opposition has done wrong, read aloud. They lose attack power permanently.",
        gun_name:   "Compact Pistol",
        gun_desc:   "Maren keeps it in the briefcase. Has always kept it there.",
        gun_dmg_min: 9, gun_dmg_max: 16, gun_cost: 1
      )
    else
      co = PartyMember.new(
        id:         :co_counsel,
        name:       "Second Chair Solis",
        role:       :mage,
        hp:         28,
        atk:        7,
        defense:    4,
        speed:      BASE_SPEED[:prosecutor] + 2,
        skills:     [:find_the_crack, :exhibit_suppressed],
        limit_name: "MISTRIAL",
        limit_desc: "A procedural error so catastrophic the building itself hesitates. All enemies lose speed.",
        gun_name:   nil
      )
    end
    @player.party = [co]
    co.gun_shells = rand(3..6) if co.has_gun?
    puts ""
    puts "#{co.name} takes the seat beside #{@player.husky_name}."
    puts "They have been waiting in the building since this morning."
    puts "They do not explain how they knew."
    if co.has_gun?
      puts "#{co.name} sets a #{co.gun_name} on the table between you."
      puts "\"In case the arguments stop working,\" they say."
    end
  end

  # =========================
  # BUILD COURTHOUSE (40 rooms)
  # =========================

  def build_courthouse
    @rooms = []
    room_num  = 1
    avail_followers = FOLLOWER_TEMPLATES.map { |f| f[:id] }
    avail_guns      = COURTHOUSE_GUNS.map { |g| g[:name] }

    FLOORS.each_with_index do |floor_data, floor_idx|
      theme = floor_data[:theme]
      names = ROOM_NAMES[theme].dup
      descs = ROOM_DESCS[theme].dup

      10.times do |room_in_floor|
        is_boss = (room_in_floor == 9)
        n    = is_boss ? "#{FLOOR_BOSS_NAMES[floor_idx]}'s Domain" : names[room_in_floor % names.size]
        d    = is_boss ? floor_data[:desc] : descs.sample
        lore = rand < 0.55 ? ROOM_LORE.sample : nil

        room = Room.new(
          number:       room_num,
          name:         n,
          desc:         d,
          lore:         lore,
          floor:        floor_idx + 1,
          theme:        theme,
          is_boss_room: is_boss
        )

        room.enemy = is_boss ? generate_floor_boss(floor_idx) : (rand < @encounter_rate ? generate_enemy(theme) : nil)

        # Seed followers — one per floor at most, in non-boss rooms, ~30% chance
        if !is_boss && avail_followers.any? && rand < 0.30
          fid = avail_followers.delete(avail_followers.sample)
          room.has_follower = fid
        end

        # Seed guns — scattered through rooms, ~18% chance in non-boss rooms
        if !is_boss && avail_guns.any? && rand < 0.18
          room.has_gun = avail_guns.delete(avail_guns.sample)
        end

        @rooms << room
        room_num += 1
      end
    end
  end

  def generate_enemy(theme)
    pool = ENEMY_POOL[theme] || ENEMY_POOL[:lobby]
    e    = pool.sample
    Enemy.new(
      name:    e[:name],
      hp:      rand(e[:hp][0]..e[:hp][1]),
      atk:     rand(e[:atk][0]..e[:atk][1]),
      defense: rand(e[:def][0]..e[:def][1]),
      speed:   BASE_SPEED[:prosecutor],
      desc:    e[:desc]
    )
  end

  def generate_floor_boss(floor_idx)
    hp_scale  = 35 + (floor_idx * 15)
    atk_scale = 11 + (floor_idx * 2)
    Enemy.new(
      name:    FLOOR_BOSS_NAMES[floor_idx],
      hp:      hp_scale + rand(10..20),
      atk:     atk_scale + rand(2..5),
      defense: 5 + floor_idx,
      speed:   BASE_SPEED[:floor_boss],
      desc:    FLOOR_BOSS_DESCS[floor_idx],
      is_boss: true
    )
  end

  # =========================
  # MAIN LOOP
  # =========================

  def main_loop
    show_status
    describe_room

    while @running && @player.alive? && @player.current_room < 40
      print "\n> "
      cmd = gets&.strip&.downcase

      # ── hidden dev command ────────────────────────────────────────────────
      # fkill: instantly kills the current room's enemy.
      # No output. No help entry. No error path. Silent.
      if cmd == "fkill"
        r = current_room
        if r&.enemy&.alive?
          r.enemy.hp = 0
          conclude_fight(r.enemy)
        end
        next
      end
      # ── end hidden command ────────────────────────────────────────────────

      handle_command(cmd)
      break unless @running && @player.alive? && @player.current_room < 40
      show_status
      describe_room
    end

    if @player.current_room >= 40 && @player.alive?
      the_verdict
    elsif !@player.alive?
      contempt_of_court
    end
  end

  def current_room
    @rooms[@player.current_room]
  end

  def show_status(verbose = false)
    r          = current_room
    floor_name = r ? FLOORS[r.floor - 1][:name] : "?"
    puts "\n[#{@player.husky_name} | #{floor_name} | Room #{@player.current_room + 1}/40]"
    puts "HP: #{@player.hp}/#{@player.max_hp} | Scraps: $#{@player.scraps} | Shells: #{@player.shells}"
    if @player.equipped_gun
      puts "Gun: #{@player.equipped_gun.name} (#{@player.equipped_gun.dmg_min}-#{@player.equipped_gun.dmg_max} dmg, #{@player.equipped_gun.cost} shell/shot)"
    else
      puts "Gun: none"
    end
    puts "Dread: #{@player.dread}/100"
    puts "Meds: #{@player.inventory[:medication]} | Motions: #{@player.inventory[:motion]} | Evidence: #{@player.inventory[:evidence]}"
    puts "Charges dismissed: #{@player.charges_dismissed}/#{@player.charges_against.size}"
    if verbose
      alive_party = @player.party.select(&:alive?)
      if alive_party.any?
        puts "Party (#{alive_party.size}):"
        alive_party.each do |p|
          gun_str = p.has_gun? ? " | Gun: #{p.gun_name} (#{p.gun_shells} shells)" : ""
          puts "  - #{p.name} (#{p.role}) HP: #{p.hp}/#{p.max_hp}#{gun_str}"
        end
      else
        puts "Party: none"
      end
    end
  end

  def describe_room(force_lore = false)
    r = current_room
    return unless r

    floor_name = FLOORS[r.floor - 1][:name]
    puts "\n[#{floor_name} — Room #{r.number}]"
    puts r.is_boss_room ? "=== #{r.name} ===" : r.name
    puts r.desc
    puts r.lore if (force_lore || !r.visited) && r.lore
    r.visited = true

    dread_desc

    # Follower encounter
    if r.has_follower && !r.flags[:follower_met]
      r.flags[:follower_met] = true
      try_recruit_follower(r.has_follower)
    end

    # Gun on ground
    if r.has_gun && !r.flags[:gun_taken]
      puts "\nA #{r.has_gun} is on the floor."
      puts "It was not there a moment ago. Or it was and the room arranged itself around it."
      puts "(Type TAKE GUN to pick it up.)"
    end

    if r.is_boss_room && r.enemy&.alive?
      puts "\n#{r.enemy.name}."
      puts r.enemy.desc
      puts "\"#{FLOOR_BOSS_LINES[r.floor - 1].sample}\""
      puts "(It will not let you pass.)"
    elsif r.enemy&.alive?
      puts "\n#{r.enemy.name} is here. #{r.enemy.desc}"
    else
      puts "\n(The room is clear. Type NEXT to advance.)"
    end

    if ((r.is_boss_room && r.enemy&.alive?) || r.enemy&.alive?) && !r.flags[:combat_triggered]
      r.flags[:combat_triggered] = true
      puts "\nIt has already noticed #{@player.husky_name}."
      puts "The building told it someone was coming."
      fight_current_room
    end
  end

  def dread_desc
    bracket = (@player.dread / 20).clamp(0, 5)
    msg     = DREAD_DESCS[bracket]
    if msg
      # Inject husky name into dread messages where relevant
      puts msg.gsub("you", @player.husky_name)
    end
  end

  # =========================
  # FOLLOWER RECRUITMENT
  # =========================

  def try_recruit_follower(follower_id)
    return if @player.followers_met.include?(follower_id)
    template = FOLLOWER_TEMPLATES.find { |f| f[:id] == follower_id }
    return unless template

    puts "\n#{template[:found_desc]}"
    puts ""
    puts template[:found_line]
    puts ""
    puts "Do they join? (y/n)"
    print "> "
    ans = gets&.strip&.downcase

    if ans == "y"
      @player.followers_met << follower_id

      member = PartyMember.new(
        id:          template[:id],
        name:        template[:name],
        role:        template[:role],
        hp:          template[:hp],
        atk:         template[:atk],
        defense:     template[:defense],
        speed:       template[:speed],
        skills:      template[:skills],
        limit_name:  template[:limit_name],
        limit_desc:  template[:limit_desc],
        gun_name:    template[:gun_name],
        gun_desc:    template[:gun_desc],
        gun_dmg_min: template[:gun_dmg_min],
        gun_dmg_max: template[:gun_dmg_max],
        gun_cost:    template[:gun_cost]
      )
      member.gun_shells = rand(4..8) if member.has_gun?
      @player.party << member

      puts "#{template[:name]} joins."
      if member.has_gun?
        puts "They are carrying a #{member.gun_name}."
        puts "\"#{member.gun_desc}\""
        puts "They have #{member.gun_shells} shells."
      end
    else
      puts "They watch you leave."
      puts "They do not say anything."
      puts "The building does."
    end
  end

  def take_gun_from_floor
    r = current_room
    return unless r.has_gun && !r.flags[:gun_taken]

    gun_data = COURTHOUSE_GUNS.find { |g| g[:name] == r.has_gun }
    unless gun_data
      puts "The gun is no longer there."
      r.flags[:gun_taken] = true
      return
    end

    gun = Gun.new(
      name:    gun_data[:name],
      desc:    gun_data[:desc],
      dmg_min: gun_data[:dmg_min],
      dmg_max: gun_data[:dmg_max],
      cost:    gun_data[:cost],
      effect:  gun_data[:effect]
    )

    puts "\n#{gun.name}."
    puts gun.desc
    puts "Damage: #{gun.dmg_min}-#{gun.dmg_max} | Shells per shot: #{gun.cost}"
    puts gun.effect == :suppress ? "Effect: Suppresses — enemy loses speed." : "" if gun.effect == :suppress
    puts gun.effect == :pierce   ? "Effect: Pierces — ignores enemy defense." : "" if gun.effect == :pierce
    puts ""
    puts "Take it? (y/n)"
    print "> "

    if gets&.strip&.downcase == "y"
      @player.equipped_gun  = gun
      shells = rand(3..7)
      @player.shells       += shells
      r.flags[:gun_taken]   = true
      puts "#{@player.husky_name} takes the #{gun.name}."
      puts "+#{shells} shells found nearby."
    else
      puts "#{@player.husky_name} leaves it."
      puts "It stays where it is."
      puts "It will be there when the next person comes through."
    end
  end

  def gun_menu
    puts "\n=== GUN ==="
    if @player.equipped_gun
      g = @player.equipped_gun
      puts "Equipped: #{g.name}"
      puts g.desc
      puts "Damage: #{g.dmg_min}-#{g.dmg_max} | Cost: #{g.cost} shell/shot"
      puts "Effect: #{g.effect}" if g.effect
    else
      puts "No gun equipped."
    end
    puts "Shells: #{@player.shells}"
    puts ""
    puts "Party guns:"
    @player.party.select { |p| p.alive? && p.has_gun? }.each do |p|
      puts "  #{p.name} — #{p.gun_name} (#{p.gun_shells} shells)"
    end
    puts ""
    puts "1. Switch gun (from party member)"
    puts "2. Unequip current gun"
    puts "Enter to cancel."
    print "> "

    case gets&.strip
    when "1"
      members_with_guns = @player.party.select { |p| p.alive? && p.has_gun? }
      if members_with_guns.empty?
        puts "No one else has a gun you can take."
      else
        members_with_guns.each_with_index { |p, i| puts "#{i + 1}. #{p.gun_name} from #{p.name}" }
        print "> "
        idx = gets.to_i - 1
        if members_with_guns[idx]
          donor     = members_with_guns[idx]
          old_gun   = @player.equipped_gun
          old_shells = @player.shells

          new_gun = Gun.new(
            name:    donor.gun_name,
            desc:    donor.gun_desc,
            dmg_min: donor.gun_dmg_min,
            dmg_max: donor.gun_dmg_max,
            cost:    donor.gun_cost
          )
          @player.equipped_gun = new_gun
          @player.shells       = donor.gun_shells

          # Give old gun back to party member if possible
          if old_gun
            donor.gun_name    = old_gun.name
            donor.gun_desc    = old_gun.desc
            donor.gun_dmg_min = old_gun.dmg_min
            donor.gun_dmg_max = old_gun.dmg_max
            donor.gun_cost    = old_gun.cost
            donor.gun_shells  = old_shells
          else
            donor.gun_name = nil
          end
          puts "#{@player.husky_name} takes the #{@player.equipped_gun.name} from #{donor.name}."
        end
      end
    when "2"
      @player.equipped_gun = nil
      puts "Gun unequipped."
    end
  end

  def show_help
    puts "\n=== COMMANDS ==="
    puts "look / l      – Re-examine the room"
    puts "next / n      – Advance (if the room is clear)"
    puts "fight         – Engage"
    puts "take gun      – Pick up a gun found in the room"
    puts "gun           – Manage equipped gun"
    puts "search        – Search for what the building doesn't want found"
    puts "status        – Full status"
    puts "charges       – Review the charges"
    puts "rest          – Regroup (costs scraps)"
    puts "save          – Save"
    puts "load          – Load"
    puts "console       – Debug console"
    puts "help          – This list"
    puts "quit          – Walk out. The door will open. This time."
  end

  # =========================
  # COMMANDS
  # =========================

  def handle_command(cmd)
    return unless cmd
    case cmd
    when "look", "l"            then describe_room(true)
    when "next", "n", "forward" then advance_room
    when "fight", "attack"      then fight_current_room
    when "take gun"             then take_gun_from_floor
    when "gun"                  then gun_menu
    when "search"               then search_room
    when "status"               then show_status(true)
    when "charges"              then show_charges
    when "rest"                 then rest
    when "save"                 then save_game
    when "load"                 then load_game
    when "console"              then debug_console
    when "help"                 then show_help
    when "quit", "exit"         then @running = false
    else
      puts "The building does not acknowledge that."
    end
  end

  # =========================
  # CHARGES
  # =========================

  def show_charges
    puts "\n=== COMMONWEALTH v. THE CLIENT ==="
    @player.charges_against.each_with_index do |c, i|
      status = i < @player.charges_dismissed ? "[DISMISSED]" : "[PENDING]  "
      puts "  #{status} #{c}"
    end
    puts ""
    puts "(#{@player.charges_dismissed} of #{@player.charges_against.size} dismissed.)"
    puts "(The building has filed seventeen additional charges in chambers.)"
    puts "(#{@player.husky_name} has not been notified. #{@player.husky_name} is being notified now.)"
  end

  # =========================
  # MOVEMENT
  # =========================

  def advance_room
    r = current_room
    return unless r

    if r.enemy&.alive?
      puts "Something is still in the room."
      puts "#{@player.husky_name} cannot leave until it is resolved."
      return
    end

    if @player.current_room >= 39
      puts "\nThe final door."
      puts "There is light under it."
      puts "#{@player.husky_name} does not know if that is a good sign."
      @player.current_room = 40
      return
    end

    @player.current_room  += 1
    @player.rooms_cleared += 1
    new_room    = current_room
    floor_cross = new_room.floor > r.floor

    if floor_cross
      puts "\n" + "=" * 50
      puts "  #{FLOORS[new_room.floor - 1][:name].upcase}"
      puts "  #{FLOORS[new_room.floor - 1][:desc]}"
      puts "=" * 50
      dread_gain = (rand(4..8) * @dread_mult).round
      @player.dread = [@player.dread + dread_gain, 100].min
      puts "The building changes around #{@player.husky_name}."
      puts "+#{dread_gain} Dread."
    end

    random_event
  end

  def random_event
    return if rand > 0.38
    hn = @player.husky_name

    case rand
    when 0.00..0.18
      dread = (rand(4..9) * @dread_mult).round
      @player.dread = [@player.dread + dread, 100].min
      events = [
        ["The lights go out.", "When they come back, #{hn} is in the same corridor.", "Something is different. Not the furniture.", "#{hn}.", "#{hn} is in a different place than they were."],
        ["The speaker system activates. No words. Just breathing.", "It knows #{hn}'s name. It doesn't say it.", "That's worse."],
        ["A door #{hn} didn't open closes.", "The sound it makes is a word.", "The word is #{hn}'s name."],
        ["The copier on this floor activates.", "It prints one sheet.", "#{hn} doesn't look at it.", "The building expected #{hn} to look at it.", "The building adjusts."]
      ]
      events.sample.each { |line| puts line }
      puts "+#{dread} Dread."
    when 0.18..0.33
      gain = rand(8..18)
      @player.scraps += gain
      events = [
        ["$#{gain} in a coat pocket.", "The coat is not #{hn}'s.", "#{hn}'s name is stitched inside the collar."],
        ["A briefcase, unlocked. $#{gain} inside.", "The case has #{hn}'s initials on the latch.", "It has always had #{hn}'s initials."],
        ["$#{gain} in an evidence envelope.", "The case number matches this one.", "The collection date is today."]
      ]
      events.sample.each { |line| puts line }
    when 0.33..0.46
      shells = rand(2..5)
      @player.shells += shells
      events = [
        ["Shells on a windowsill.", "Someone left them here. For someone.", "#{hn} suspects they left them.", "#{hn} has not been on this floor before."],
        ["A desk drawer, slightly open. #{shells} shells inside.", "A sticky note: FOR THE DEFENSE.", "The note is in #{hn}'s handwriting."],
        ["#{shells} shells in the lost property box.", "The label on the box reads #{hn}'s name.", "The lost property box is always here.", "#{hn} has never been here before."]
      ]
      events.sample.each { |line| puts line }
      puts "+#{shells} shells."
    when 0.46..0.58
      @player.inventory[:motion] += 1
      events = [
        ["A motion to dismiss. Filing date: tomorrow. Already stamped.", "The signature line is blank.", "Below it, in small print: SIGN WHEN READY.", "+1 Motion."],
        ["A motion filed in the wrong folder.", "The wrong folder has #{hn}'s name on the tab.", "The motion argues #{hn}'s position perfectly.", "+1 Motion."],
        ["A motion slid under a door. From the other side.", "No one is on the other side.", "+1 Motion."]
      ]
      events.sample.each { |line| puts line }
    when 0.58..0.70
      @player.inventory[:medication] += 1
      events = [
        ["A bottle with #{hn}'s name on the label.", "There was no prescription for this.", "The dosage instructions are in #{hn}'s handwriting.", "+1 Medication."],
        ["Medication in an unlocked cabinet.", "The cabinet was locked when #{hn} passed it.", "The label has been updated. Today's date. #{hn}'s name.", "+1 Medication."],
        ["A blister pack on a waiting room chair.", "The chair was empty a moment ago.", "The medication is the kind that helps with buildings like this.", "+1 Medication."]
      ]
      events.sample.each { |line| puts line }
    when 0.70..0.83
      dread = (rand(5..11) * @dread_mult).round
      @player.dread = [@player.dread + dread, 100].min
      puts ROOM_LORE.sample
      puts "+#{dread} Dread."
    else
      dread = (rand(3..8) * @dread_mult).round
      @player.dread = [@player.dread + dread, 100].min
      lines = [
        ["The speaker system activates.", "\"#{FLOOR_BOSS_LINES.flatten.sample}\"", "There is no speaker system in this part of the building.", "The voice knew #{hn}'s name before it started the sentence."],
        ["A phone rings. In a room with no phones.", "#{hn} answers it.", "It is the building.", "The building is calling to confirm #{hn}'s attendance.", "#{hn} did not know attendance was optional."],
        ["The elevator arrives. #{hn} did not press the button.", "The floor indicator shows a level that doesn't exist.", "The doors open.", "The doors close.", "The floor indicator returns to normal.", "Nothing has changed.", "Something has changed."]
      ]
      lines.sample.each { |line| puts line }
      puts "+#{dread} Dread."
    end

    dread_collapse if @player.dread >= 100
  end

  def dread_collapse
    hn = @player.husky_name
    puts "\n" + "=" * 55
    puts ""
    puts "#{hn} stops in the middle of the corridor."
    puts ""
    puts "Not because something happened."
    puts "Because nothing did."
    puts ""
    puts "Because the carpet pattern repeated exactly as it should"
    puts "and the fluorescent light buzzed at the correct frequency"
    puts "and the clock showed a time that could be any time"
    puts "and the building was exactly what it appeared to be."
    puts ""
    puts "A place where cases are decided."
    puts "A place that has decided this one."
    puts "A place that decided it before #{hn} walked in."
    puts "A place that decided it before #{hn} was born."
    puts ""
    puts "#{hn} sits down on a bench that was not there a moment ago."
    puts "The bench fits perfectly."
    puts "The building has always had #{hn}'s measurements."
    puts ""
    puts "#{hn} sits there for a long time."
    puts ""
    puts "The client is in the courtroom above."
    puts "The client is waiting."
    puts "The client has always been waiting."
    puts "That is the thing #{hn} was not supposed to understand."
    puts ""
    puts "When they find #{hn}, there is no distress."
    puts "That is the part they note in the record."
    puts "Not that #{hn} broke."
    puts "That #{hn} was calm."
    puts "That #{hn} had understood something."
    puts "That the understanding was the ending."
    puts ""
    puts "The client is placed in the custody of the building."
    puts "The client does not react."
    puts "The client has never reacted."
    puts "That was always the worst part."
    puts "#{hn} understands now why."
    puts ""
    puts "The client knew this was going to happen."
    puts "The client has always known."
    puts "That was the charge."
    puts "Not the vase."
    puts "Knowing."
    puts ""
    puts "=" * 55
    @running = false
  end

  # =========================
  # SEARCH
  # =========================

  def search_room
    r = current_room
    if r.enemy&.alive?
      puts "#{@player.husky_name} cannot search with an active witness in the room."
      return
    end

    puts "#{@player.husky_name} looks for what the building doesn't want found."
    found = false

    if rand < 0.38
      gain = rand(8..20)
      @player.scraps += gain
      puts "Cash in a filing cabinet. $#{gain}."
      puts "The case number on the folder matches this one."
      found = true
    end

    if rand < 0.30
      shells = rand(2..5)
      @player.shells += shells
      puts "Shells in a drawer. +#{shells}."
      found = true
    end

    if rand < 0.20
      @player.inventory[:motion] += 1
      puts "A motion to dismiss between deposition transcripts. It was waiting."
      puts "+1 Motion."
      found = true
    end

    if rand < 0.15
      @player.inventory[:medication] += 1
      puts "Medication in an unlocked drawer. +1 Medication."
      found = true
    end

    if rand < 0.18
      @player.inventory[:evidence] += 1
      puts "Something the prosecution filed incorrectly."
      puts "Or correctly. #{@player.husky_name} is not sure which serves the case."
      puts "+1 Evidence."
      found = true
    end

    if rand < 0.22
      dread = (rand(3..7) * @dread_mult).round
      @player.dread = [@player.dread + dread, 100].min
      puts ROOM_LORE.sample
      puts "+#{dread} Dread."
      found = true
    end

    unless found
      puts "Nothing."
      puts "The room has already been cleared. Before #{@player.husky_name}."
    end

    dread_collapse if @player.dread >= 100
  end

  # =========================
  # REST
  # =========================

  def rest
    r = current_room
    if r.enemy&.alive?
      puts "The room will not allow it."
      return
    end

    cost = 20
    if @player.scraps < cost
      puts "#{@player.husky_name} cannot afford to stop. ($#{cost} required.)"
      return
    end

    @player.scraps -= cost
    heal  = rand(10..18)
    dread = (rand(3..6) * @dread_mult).round
    @player.hp    = [@player.hp + heal, @player.max_hp].min
    @player.dread = [@player.dread + dread, 100].min

    hn = @player.husky_name
    rest_scenes = [
      ["#{hn} finds a chair that faces a wall. Sits in it.",
       "The wall has a crack in it that looks like a filing number.",
       "#{hn} does not read the filing number.",
       "The building adjusts."],
      ["#{hn} sits on the floor of the hallway.",
       "The carpet is warm here. It has always been warm here.",
       "The warmth knows #{hn}'s name.",
       "#{hn} breathes. The building breathes back."],
      ["#{hn} finds a waiting room bench and sits.",
       "There is a magazine on the seat.",
       "The cover story is about #{hn}.",
       "The article is sympathetic.",
       "That is worse than the alternative."],
      ["#{hn} leans against the wall for a moment.",
       "The wall leans back.",
       "Not aggressively.",
       "Patiently.",
       "The building is very patient."]
    ]
    rest_scenes.sample.each { |line| puts line }
    puts "+#{heal} HP. +#{dread} Dread. Rest is not free here."
    dread_collapse if @player.dread >= 100
  end

  # =========================
  # COMBAT
  # =========================

  def fight_current_room
    r = current_room
    return unless r&.enemy&.alive?

    puts "\n[#{r.enemy.name}]"
    puts r.enemy.desc
    puts "HP: #{r.enemy.hp} | ATK: #{r.enemy.atk} | DEF: #{r.enemy.defense}"

    if r.enemy.is_boss
      puts "\n\"#{FLOOR_BOSS_LINES[r.floor - 1].sample}\""
    end

    battle(r.enemy)
  end

  def battle(enemy)
    atb_player = 0
    atb_enemy  = 0

    until !enemy.alive? || !@player.alive?
      show_combat_status(enemy)

      atb_player += @player.speed
      atb_enemy  += enemy.speed

      if atb_player >= 100
        atb_player = 0
        player_combat_turn(enemy)
        next unless @running
      end

      if atb_enemy >= 100 && enemy.alive?
        atb_enemy = 0
        enemy_turn(enemy)
      end

      if @player.dread >= 100
        dread_collapse
        return
      end
    end

    conclude_fight(enemy) if @player.alive? && !enemy.alive?
  end

  def show_combat_status(enemy)
    hn = @player.husky_name
    puts "\n--- ---"
    puts "#{hn}: HP #{@player.hp}/#{@player.max_hp} | Dread: #{@player.dread} | Shells: #{@player.shells}"
    puts "Gun: #{@player.equipped_gun ? @player.equipped_gun.name : 'none'}"
    puts "#{enemy.name}: HP #{enemy.hp}/#{enemy.max_hp}"
    @player.party.select(&:alive?).each do |p|
      g = p.has_gun? ? " [#{p.gun_name}, #{p.gun_shells}sh]" : ""
      puts "  #{p.name}: HP #{p.hp}/#{p.max_hp}#{g}"
    end
    puts "--- ---"
  end

  SKILL_DESCRIPTIONS = {
    aggressive_cross:   "Relentless cross-examination. High damage, dread spike.",
    strike_from_record: "Strike testimony. Lowers enemy ATK.",
    procedural_block:   "Procedural objection. Boost party defense.",
    motion_to_suppress: "Suppress evidence. Enemy loses speed.",
    find_the_crack:     "Find what the building is hiding. Lower enemy DEF.",
    exhibit_suppressed: "A suppressed exhibit re-enters the record. Damage and dread drop."
  }

  def player_combat_turn(enemy)
    hn = @player.husky_name
    puts "\n#{hn}'s turn."

    options = ["1. Object (Attack)", "2. Item", "3. Hold Ground", "4. Co-Counsel"]
    options << "5. Shoot [#{@player.shells} shells]" if @player.equipped_gun
    options << "L. Limit Break" if @player.party.any? { |p| p.limit_ready }
    puts options.join("  ")
    print "> "

    input = gets&.strip

    # ── hidden combat fkill ──────────────────────────────────────────────────
    if input&.downcase == "fkill"
      enemy.hp = 0
      puts "."
      return
    end
    # ── end hidden ──────────────────────────────────────────────────────────

    case input
    when "1"
      dmg = [(@player.atk - enemy.defense) * @damage_mult, 1].max.round
      enemy.hp = [enemy.hp - dmg, 0].max
      puts "\"Objection.\" The word lands like something physical."
      puts "#{enemy.name} takes #{dmg}."
      puts "#{enemy.name} stops." if enemy.hp <= 0
    when "2"
      use_item_in_combat(enemy)
    when "3"
      @player.defense += 2
      puts "#{hn} does not speak. Holds position."
      puts "The building expected movement. #{hn} is still."
    when "4"
      use_party_skill(enemy)
    when "5"
      shoot_enemy(enemy, @player.equipped_gun, @player)
    when "l", "L"
      use_limit_break(enemy)
    else
      puts "#{hn} hesitates. The building notes this."
    end
  end

  def shoot_enemy(enemy, gun, shooter)
    unless gun
      puts "No gun equipped."
      return
    end

    shells_available = (shooter.is_a?(Player) ? shooter.shells : shooter.gun_shells)

    if shells_available < gun.cost
      puts "Not enough shells. (Need #{gun.cost}, have #{shells_available}.)"
      return
    end

    if shooter.is_a?(Player)
      @player.shells -= gun.cost
    else
      shooter.gun_shells -= gun.cost
    end

    dmg = rand(gun.dmg_min..gun.dmg_max)

    if gun.effect == :pierce
      # pierce ignores defense
      enemy.hp = [enemy.hp - dmg, 0].max
      puts "The #{gun.name} fires. The shot goes through."
      puts "#{enemy.name} takes #{dmg} — defense ignored."
    elsif gun.effect == :suppress
      enemy.hp = [enemy.hp - dmg, 0].max
      enemy.speed = [enemy.speed - 3, 1].max
      puts "The #{gun.name} fires. #{enemy.name} takes #{dmg}."
      puts "Something suppresses. Enemy speed drops."
    else
      actual = [dmg - enemy.defense, 1].max
      enemy.hp = [enemy.hp - actual, 0].max
      puts "The #{gun.name} fires. #{enemy.name} takes #{actual}."
    end

    name_str = shooter.is_a?(Player) ? @player.husky_name : shooter.name
    shells_left = shooter.is_a?(Player) ? @player.shells : shooter.gun_shells
    puts "(#{name_str} has #{shells_left} shells remaining.)"
    puts "#{enemy.name} stops." if enemy.hp <= 0
  end

  def use_party_skill(enemy)
    alive = @player.party.select(&:alive?)
    if alive.empty?
      puts "No one else is standing."
      return
    end

    puts "\nChoose party member:"
    alive.each_with_index { |p, i| puts "  #{i + 1}. #{p.name}" }
    print "> "
    idx   = gets.to_i - 1
    actor = alive[idx] || alive.first

    puts "\n#{actor.name}:"
    options = actor.skills.each_with_index.map { |s, i| "  #{i + 1}. #{s.to_s.gsub('_', ' ').capitalize} — #{SKILL_DESCRIPTIONS[s] || '?'}" }
    options << "  #{actor.skills.size + 1}. Shoot [#{actor.gun_shells} shells]" if actor.has_gun?
    puts options
    print "> "
    choice = gets.to_i - 1

    if actor.has_gun? && choice == actor.skills.size
      g = Gun.new(name: actor.gun_name, desc: actor.gun_desc,
                  dmg_min: actor.gun_dmg_min, dmg_max: actor.gun_dmg_max,
                  cost: actor.gun_cost)
      shoot_enemy(enemy, g, actor)
      return
    end

    skill = actor.skills[choice]
    return puts("Nothing happens.") unless skill

    hn = @player.husky_name

    case skill
    when :aggressive_cross
      dmg   = (rand(11..18) * @damage_mult).round
      dread = (rand(4..7) * @dread_mult).round
      enemy.hp      = [enemy.hp - dmg, 0].max
      @player.dread = [@player.dread + dread, 100].min
      puts "#{actor.name} tears the testimony apart."
      puts "#{enemy.name} takes #{dmg}. +#{dread} Dread. It costs #{hn} something."
    when :strike_from_record
      enemy.atk -= 3
      puts "#{actor.name} moves to strike. \"Motion granted.\" #{enemy.name} ATK -3."
    when :procedural_block
      @player.defense += 2
      @player.party.each { |p| p.defense += 1 }
      puts "#{actor.name} raises a procedural objection. Party defense up."
    when :motion_to_suppress
      enemy.speed -= 4
      puts "#{actor.name} files a motion to suppress. #{enemy.name} loses momentum."
    when :find_the_crack
      enemy.defense -= 3
      dread = (rand(2..5) * @dread_mult).round
      @player.dread = [@player.dread + dread, 100].min
      puts "#{actor.name} finds what the building tried to hide. #{enemy.name} DEF -3. +#{dread} Dread."
    when :exhibit_suppressed
      dmg  = (rand(9..15) * @damage_mult).round
      drop = (8 * @dread_mult).round
      enemy.hp      = [enemy.hp - dmg, 0].max
      @player.dread = [@player.dread - drop, 0].max
      puts "#{actor.name} re-enters a suppressed exhibit. #{enemy.name} takes #{dmg}. -#{drop} Dread."
    end

    unless actor.limit_ready
      if actor.hp < (actor.max_hp * 0.30) || @player.dread > 65
        actor.limit_ready = true
        puts "\n#{actor.name}'s limit is ready. (Type L on #{@player.husky_name}'s next turn.)"
      end
    end
  end

  def use_limit_break(enemy)
    actor = @player.party.find { |p| p.limit_ready && p.alive? }
    unless actor
      puts "No limit is ready."
      return
    end
    actor.limit_ready = false

    case actor.limit_name
    when "SUSTAINED. SUSTAINED. SUSTAINED."
      puts "\n\"#{actor.limit_name}\""
      3.times do
        dmg      = (rand(8..13) * @damage_mult).round
        enemy.hp = [enemy.hp - dmg, 0].max
        puts "The objection lands. #{enemy.name} takes #{dmg}."
        break if enemy.hp <= 0
      end
    when "THE RECORD WILL REFLECT"
      puts "\n\"#{actor.limit_name}\""
      enemy.atk -= 4; enemy.defense -= 2
      puts "#{enemy.name} ATK -4, DEF -2. It cannot argue with the record."
    when "MISTRIAL"
      puts "\n\"#{actor.limit_name}\""
      enemy.speed   = 1
      drop = (15 * @dread_mult).round
      @player.dread = [@player.dread - drop, 0].max
      puts "#{enemy.name} loses all momentum. The building hesitates. -#{drop} Dread."
    when "MOTION TO COMPEL"
      puts "\n\"#{actor.limit_name}\""
      enemy.atk -= 3; enemy.defense -= 3; enemy.speed -= 3
      puts "The opposition is compelled to reveal everything. All stats reduced."
    when "MATERIAL WITNESS"
      puts "\n\"#{actor.limit_name}\""
      dmg      = (rand(28..40) * @damage_mult).round
      enemy.hp = [enemy.hp - dmg, 0].max
      puts "#{actor.name} testifies to something the building cannot refute. #{enemy.name} takes #{dmg}."
    when "REASONABLE DOUBT"
      puts "\n\"#{actor.limit_name}\""
      enemy.speed = 0
      2.times do
        dmg      = (rand(10..16) * @damage_mult).round
        enemy.hp = [enemy.hp - dmg, 0].max
        puts "Doubt introduced. #{enemy.name} takes #{dmg}."
      end
      puts "#{enemy.name} cannot act."
    when "READ BACK THE RECORD"
      puts "\n\"#{actor.limit_name}\""
      dmg  = (rand(15..25) * @damage_mult).round
      drop = (20 * @dread_mult).round
      enemy.hp      = [enemy.hp - dmg, 0].max
      @player.dread = [@player.dread - drop, 0].max
      puts "Every word spoken in this building, read back at once."
      puts "#{enemy.name} takes #{dmg}. -#{drop} Dread."
    when "I KNOW WHAT YOU DID"
      puts "\n\"#{actor.limit_name}\""
      enemy.defense = 0; enemy.speed = 0
      puts "The janitor has seen everything."
      puts "#{enemy.name} has no defense left and cannot move."
    else
      dmg      = (rand(20..35) * @damage_mult).round
      enemy.hp = [enemy.hp - dmg, 0].max
      puts "#{actor.name}'s limit fires. #{enemy.name} takes #{dmg}."
    end
  end

  def enemy_turn(enemy)
    return unless enemy.alive?
    hn = @player.husky_name

    if enemy.is_boss && rand < 0.32
      dread = (rand(6..13) * @dread_mult).round
      @player.dread = [@player.dread + dread, 100].min
      puts "#{enemy.name} #{BOSS_PASSIVE_LINES.sample}"
      puts "(#{hn} notices. The building wants #{hn} to notice.)"
      puts "+#{dread} Dread."
      return
    end

    # Boss may also target party members
    target_party = @player.party.select(&:alive?)
    target = rand < 0.6 ? @player : (target_party.empty? ? @player : target_party.sample)

    dmg = [(enemy.atk - (target.is_a?(Player) ? @player.defense : target.defense)) * @damage_mult, 1].max.round

    if target.is_a?(Player)
      @player.hp -= dmg
      verbs = [
        "presents evidence #{hn} has never seen before. #{hn} has seen it before.",
        "calls a witness. The witness describes #{hn}. Accurately.",
        "reads from a document. The document is about #{hn}. The date is wrong.",
        "approaches the bench. The judge does not look up. The judge has already decided."
      ]
      puts "#{enemy.name} #{verbs.sample}"
      puts "#{hn} takes #{dmg}."
      puts "#{hn} collapses." if @player.hp <= 0
      @player.defense = [@player.defense, 4].min
    else
      target.hp -= dmg
      puts "#{enemy.name} turns on #{target.name}. #{target.name} takes #{dmg}."
      puts "#{target.name} goes down." if target.hp <= 0
    end
  end

  def use_item_in_combat(enemy)
    hn = @player.husky_name
    puts "\nItems:"
    puts "1. Medication (#{@player.inventory[:medication]}) — restore HP"
    puts "2. Motion to Dismiss (#{@player.inventory[:motion]}) — dismiss a charge, reduce dread"
    puts "3. Evidence (#{@player.inventory[:evidence]}) — damage + dread reduction"
    print "> "

    case gets&.strip
    when "1"
      if @player.inventory[:medication] > 0
        @player.inventory[:medication] -= 1
        heal = rand(12..18)
        @player.hp = [@player.hp + heal, @player.max_hp].min
        puts "#{hn} takes the medication. +#{heal} HP."
      else
        puts "None left."
      end
    when "2"
      if @player.inventory[:motion] > 0
        @player.inventory[:motion] -= 1
        if @player.charges_dismissed < @player.charges_against.size
          @player.charges_dismissed += 1
          drop = (rand(8..14) * @dread_mult).round
          @player.dread = [@player.dread - drop, 0].max
          puts "#{hn} files the motion mid-session. \"Motion granted.\""
          puts "One charge dismissed. -#{drop} Dread."
        else
          puts "All charges have been addressed."
        end
      else
        puts "No motions available."
      end
    when "3"
      if @player.inventory[:evidence] > 0
        @player.inventory[:evidence] -= 1
        dmg  = (rand(10..18) * @damage_mult).round
        drop = (7 * @dread_mult).round
        enemy.hp      = [enemy.hp - dmg, 0].max
        @player.dread = [@player.dread - drop, 0].max
        puts "#{hn} presents the evidence. #{enemy.name} takes #{dmg}. -#{drop} Dread."
      else
        puts "No evidence to present."
      end
    else
      puts "#{hn} closes the briefcase."
    end
  end

  def conclude_fight(enemy)
    puts "\n#{enemy.name} stops."
    puts "Not because it has been defeated."
    puts "Because it has run out of argument. For now."

    gain  = rand(10..22)
    gain += rand(20..35) if enemy.is_boss
    @player.scraps += gain
    puts "#{@player.husky_name} finds $#{gain} in the room."

    # Shell drops
    if rand < 0.40
      shells = rand(2..5)
      @player.shells += shells
      puts "#{shells} shells on the floor."
    end

    if rand < 0.28
      @player.inventory[:motion] += 1
      puts "A motion to dismiss, dropped. +1 Motion."
    end

    if enemy.is_boss
      drop       = (12 * @dread_mult).round
      floor_name = FLOORS[current_room.floor - 1][:name]
      @player.dread = [@player.dread - drop, 0].max
      puts "\n#{floor_name} is quieter now. Not safe. Quieter."
      puts "-#{drop} Dread."
    end
  end

  # =========================
  # ENDINGS
  # =========================

  def the_verdict
    clear
    dismissed = @player.charges_dismissed
    total     = @player.charges_against.size
    hn        = @player.husky_name

    puts <<~TEXT

    Room 40.

    The deliberation room.

    #{hn} has been in this building for a long time.
    The lights have not changed.
    They were always this color.
    The husky understands now that this is the color of judgment.

    The door at the end of the deliberation room opens.

    The jury files back in.

    #{hn} has never seen them before.
    #{hn} has been seeing them the whole time.

    TEXT

    sleep 1
    puts "On the charges:"
    puts ""
    @player.charges_against.each_with_index do |charge, i|
      verdict = i < dismissed ? "NOT GUILTY." : "GUILTY."
      puts "  #{charge}"
      puts "  #{verdict}"
      puts ""
      sleep 0.3
    end
    sleep 1

    if dismissed == total
      puts "All charges dismissed."
      puts ""
      puts "The judge looks at #{hn} for a long time."
      puts "\"The husky found something in this building we did not leave for it.\""
      puts "\"We will have to correct that.\""
      puts ""
      puts "The door opens."
      puts "The client walks out first."
      puts "Does not look back."
      puts "Has never looked back."
      puts "#{hn} follows."
      puts ""
      puts "Outside, the light is wrong. Too much. Too immediate."
      puts "The building watches from every window."
      puts "It is already preparing the next filing."
    elsif dismissed >= (total / 2.0).ceil
      puts "Partial acquittal."
      puts ""
      puts "\"The client will be remanded for the remaining counts.\""
      puts "\"Counsel may appeal.\""
      puts ""
      puts "The client is already asleep on the defense table."
      puts "The bailiff photographs this for the record."
      puts ""
      puts "#{hn} will appeal. The building will be waiting."
    else
      puts "Conviction on most counts."
      puts ""
      puts "The gavel comes down. It is the first sound here that has felt real."
      puts ""
      puts "The client does not react."
      puts "#{hn} has decided that makes it worse."
      puts ""
      puts "#{hn} files the appeal on the steps outside. In the rain. Alone."
      puts "The building is lit from every floor."
      puts "It does not look like a building."
      puts "It looks like something deciding."
    end

    sleep 1
    puts ""
    puts "#{hn}."
    if @player.party.any?
      survived = @player.party.select(&:alive?)
      puts "Followers who made it: #{survived.empty? ? 'none' : survived.map(&:name).join(', ')}."
    end
    puts "Rooms cleared: #{@player.rooms_cleared}/40."
    puts "Dread at verdict: #{@player.dread}/100."
    puts "Charges dismissed: #{dismissed}/#{total}."
    puts ""

    case @player.dread
    when 0..25  then puts "#{hn} walks away mostly intact."
    when 26..55 then puts "#{hn} walks away. Walking will have to be enough."
    when 56..80
      puts "Something about the angle of #{hn}'s shoulders"
      puts "when the husky left the building will not go back to what it was."
    else
      puts "#{hn} leaves the building."
      puts "The building does not leave #{hn}."
      puts "That is not a metaphor."
    end

    sleep 1
    puts <<~TEASE

    Somewhere in the records room on the third floor,
    in a cabinet that was locked before #{hn} arrived,
    a new folder has been added.

    COMMONWEALTH v. THE CLIENT — CASE II

    The filing date is four months from now.
    The judge has already signed the summons.
    The defendant's chair still has the claw marks in it.

    They always have the claw marks in it.


    In the basement of this building,
    beneath the sub-basement,
    beneath the floor that doesn't appear on blueprints,
    there is a door.

    The door was not put here by the city.
    The door was not put here by the architects.
    The door was here before the building.
    The building was built around it.

    On the other side of the door:
    a smell.

    Old paper.
    Old ink.
    Something that has been filed and filed and filed
    for longer than filing has existed.

    The Infinite Library has a courthouse annex.
    It has always had a courthouse annex.
    The cases that reach this building
    began their processing there.

    Somewhere in the stacks,
    #{hn}'s name is in a ledger.

    It has been there a long time.

    D A R K F L O O F
    THE NEXT CASE

    TEASE

    @running = false
  end

  def contempt_of_court
    clear
    hn = @player.husky_name
    puts "\n#{hn} does not finish the trial."
    puts ""
    puts "Not because #{hn} gave up."
    puts "Because the building ran out of patience."
    puts "The building has very little patience."
    puts "The building has never needed to have patience."
    puts "The building has always gotten what it was waiting for."
    puts ""
    puts "Room #{@player.current_room + 1} of 40."
    puts "Floor #{current_room&.floor || '?'}."
    puts ""
    puts "The case continues in #{hn}'s absence."
    puts "The building has argued for the defense before."
    puts "It does not do it well."
    puts "It does not do it at all."
    puts "This is intentional."
    puts ""
    puts "The client is found guilty on all counts."
    puts "The client does not react."
    puts "The client has never reacted."
    puts ""
    puts "The defendant's chair still has the claw marks in it."
    puts "New ones now."
    puts "No one will comment on them."
    puts "No one has ever commented on them."
    puts ""
    puts "That has always been the worst part."
    puts "#{hn} knew that."
    puts "That is why the building chose #{hn}."
    @running = false
  end

  # =========================
  # SAVE / LOAD
  # =========================

  def save_game
    data = {
      player: {
        name:              @player.name,
        husky_name:        @player.husky_name,
        hp:                @player.hp,
        max_hp:            @player.max_hp,
        atk:               @player.atk,
        defense:           @player.defense,
        speed:             @player.speed,
        scraps:            @player.scraps,
        shells:            @player.shells,
        inventory:         @player.inventory,
        dread:             @player.dread,
        current_room:      @player.current_room,
        rooms_cleared:     @player.rooms_cleared,
        argument_style:    @player.argument_style,
        charges_against:   @player.charges_against,
        charges_dismissed: @player.charges_dismissed,
        followers_met:     @player.followers_met,
        equipped_gun:      @player.equipped_gun ? {
          name: @player.equipped_gun.name, desc: @player.equipped_gun.desc,
          dmg_min: @player.equipped_gun.dmg_min, dmg_max: @player.equipped_gun.dmg_max,
          cost: @player.equipped_gun.cost, effect: @player.equipped_gun.effect
        } : nil,
        party: @player.party.map do |p|
          { id: p.id, name: p.name, role: p.role,
            hp: p.hp, max_hp: p.max_hp,
            atk: p.atk, defense: p.defense, speed: p.speed,
            skills: p.skills, limit_name: p.limit_name,
            limit_desc: p.limit_desc, limit_ready: p.limit_ready,
            gun_name: p.gun_name, gun_desc: p.gun_desc,
            gun_dmg_min: p.gun_dmg_min, gun_dmg_max: p.gun_dmg_max,
            gun_cost: p.gun_cost, gun_shells: p.gun_shells }
        end
      },
      room_states:    @rooms.map { |r| { visited: r.visited, flags: r.flags, enemy_hp: r.enemy&.hp } },
      difficulty:     @difficulty,
      damage_mult:    @damage_mult,
      dread_mult:     @dread_mult,
      encounter_rate: @encounter_rate
    }
    File.write("darkfloof_judgment_day_save.json", JSON.pretty_generate(data))
    puts "The court reporter notes that #{@player.husky_name} has saved their position."
    puts "It will not help."
  end

  def load_game
    unless File.exist?("darkfloof_judgment_day_save.json")
      puts "No save file. The building has no record of a previous visit."
      puts "(The building is lying.)"
      return
    end

    data = JSON.parse(File.read("darkfloof_judgment_day_save.json"))
    p    = data["player"]

    @player = Player.new(p["name"], p["husky_name"] || p["name"])
    @player.hp                 = p["hp"]
    @player.max_hp             = p["max_hp"]
    @player.atk                = p["atk"]
    @player.defense            = p["defense"]
    @player.speed              = p["speed"]
    @player.scraps             = p["scraps"]
    @player.shells             = p["shells"] || 0
    @player.inventory          = p["inventory"].transform_keys(&:to_sym)
    @player.dread              = p["dread"]
    @player.current_room       = p["current_room"]
    @player.rooms_cleared      = p["rooms_cleared"]
    @player.argument_style     = p["argument_style"]&.to_sym
    @player.charges_against    = p["charges_against"]
    @player.charges_dismissed  = p["charges_dismissed"]
    @player.followers_met      = (p["followers_met"] || []).map(&:to_sym)

    if p["equipped_gun"]
      g = p["equipped_gun"]
      @player.equipped_gun = Gun.new(
        name:    g["name"], desc: g["desc"],
        dmg_min: g["dmg_min"], dmg_max: g["dmg_max"],
        cost:    g["cost"], effect: g["effect"]&.to_sym
      )
    end

    @player.party = (p["party"] || []).map do |pd|
      pm = PartyMember.new(
        id:          pd["id"].to_sym,
        name:        pd["name"],
        role:        pd["role"].to_sym,
        hp:          pd["hp"],
        atk:         pd["atk"],
        defense:     pd["defense"],
        speed:       pd["speed"],
        skills:      pd["skills"].map(&:to_sym),
        limit_name:  pd["limit_name"],
        limit_desc:  pd["limit_desc"],
        gun_name:    pd["gun_name"],
        gun_desc:    pd["gun_desc"],
        gun_dmg_min: pd["gun_dmg_min"] || 0,
        gun_dmg_max: pd["gun_dmg_max"] || 0,
        gun_cost:    pd["gun_cost"] || 1
      )
      pm.max_hp      = pd["max_hp"]
      pm.limit_ready = pd["limit_ready"]
      pm.gun_shells  = pd["gun_shells"] || 0
      pm
    end

    @difficulty     = data["difficulty"].to_sym
    @damage_mult    = data["damage_mult"]
    @dread_mult     = data["dread_mult"]
    @encounter_rate = data["encounter_rate"]

    build_courthouse

    (data["room_states"] || []).each_with_index do |rs, i|
      next unless @rooms[i]
      @rooms[i].visited = rs["visited"]
      @rooms[i].flags   = rs["flags"]
      @rooms[i].enemy.hp = rs["enemy_hp"] if rs["enemy_hp"] && @rooms[i].enemy
    end

    puts "The building remembers #{@player.husky_name}."
    puts "The husky wishes it didn't."
    main_loop
  end

  # =========================
  # DEBUG CONSOLE
  # =========================

  def debug_console
    puts "\n=== DEBUG ==="
    puts "1. Full heal"
    puts "2. Add scraps"
    puts "3. Add shells"
    puts "4. Add medication"
    puts "5. Add motions"
    puts "6. Set dread"
    puts "7. Dismiss all charges"
    puts "8. Give all follower guns shells"
    puts "9. Skip to floor"
    puts "0. Cancel"
    print "> "

    case gets&.strip
    when "1"
      @player.hp = @player.max_hp
      puts "Healed."
    when "2"
      @player.scraps += 100
      puts "Scraps: $#{@player.scraps}"
    when "3"
      @player.shells += 20
      puts "Shells: #{@player.shells}"
    when "4"
      @player.inventory[:medication] += 3
      puts "Medication added."
    when "5"
      @player.inventory[:motion] += 3
      puts "Motions added."
    when "6"
      print "Dread value (0-100): "
      @player.dread = gets.to_i.clamp(0, 100)
      puts "Set."
    when "7"
      @player.charges_dismissed = @player.charges_against.size
      puts "All charges dismissed."
    when "8"
      @player.party.each { |p| p.gun_shells += 10 if p.has_gun? }
      puts "Party gun shells topped up."
    when "9"
      print "Floor (1-4): "
      floor = gets.to_i.clamp(1, 4)
      @player.current_room = (floor - 1) * 10
      puts "Moved to floor #{floor}, room #{@player.current_room + 1}."
    else
      puts "Console closed."
    end
  end

end

# =========================
# ENTRY POINT
# =========================

if __FILE__ == $0
  Game.new.run
end
