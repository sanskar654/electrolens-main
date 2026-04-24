import random

random.seed(42)

questions: list[dict] = []
id_counter: int = 1
used_questions: set[str] = set()

def add_q(q: str, options: list[str], correct_idx: int, exp: str, diff: str) -> None:
    global id_counter
    # avoid duplication
    if q in used_questions:
        return
    used_questions.add(q)
    
    opts_with_idx = list(enumerate(options))
    random.shuffle(opts_with_idx)
    
    new_options: list[str] = []
    new_correct: int = 0
    for i, (old_idx, opt_text) in enumerate(opts_with_idx):
        new_options.append(str(opt_text))
        if old_idx == correct_idx:
            new_correct = i
            
    questions.append({
        "id": "q" + str(id_counter),
        "question": q,
        "options": new_options,
        "correctAnswerIndex": new_correct,
        "explanation": exp,
        "difficulty": diff
    })
    id_counter += 1

# Base Electronics/Component/Microcontroller Data
components = [
    ("Relay", "Act as an electrically operated switch", "It uses an electromagnet to mechanically operate a switch.", "medium"),
    ("Servo Motor", "Provide precise angular positioning", "Servos receive PWM signals to hold specific angles (e.g., 0-180 degrees).", "medium"),
    ("DC Motor", "Convert direct current into continuous rotational motion", "DC motors spin continuously when voltage is applied.", "easy"),
    ("Stepper Motor", "Rotate in discrete precise steps", "Steppers move exactly a certain number of degrees per pulse.", "hard"),
    ("Breadboard", "Allow quick, solderless prototyping", "Internal metal clips connect components temporarily.", "easy"),
    ("Capacitor", "Store and release electrical energy", "It filters noise and stabilizes power supplies.", "easy"),
    ("Inductor", "Store energy in a magnetic field", "It resists changes in electrical current.", "medium"),
    ("Diode", "Allow current flow in only one direction", "It acts like a one-way valve to protect circuits from reverse polarity.", "easy"),
    ("Zener Diode", "Provide precise voltage regulation", "It allows current to flow backwards when a specific breakdown voltage is reached.", "hard"),
    ("LED", "Emit light when current flows through it", "Light Emitting Diodes require a resistor strictly to limit current.", "easy"),
    ("RGB LED", "Emit multiple colors using red, green, and blue diodes", "By varying PWM on the R, G, and B pins, any color can be mixed.", "medium"),
    ("LDR (Photoresistor)", "Change resistance based on light intensity", "Resistance decreases as ambient light increases.", "easy"),
    ("Potentiometer", "Act as a variable resistor", "Turning the knob changes the resistance, allowing for analog input control.", "easy"),
    ("PIR Sensor", "Detect motion via infrared signatures", "Passive Infrared sensors detect moving heat sources like humans.", "medium"),
    ("Ultrasonic Sensor (HC-SR04)", "Measure distance using sound waves", "It pings a high-frequency sound and times the echo.", "medium"),
    ("DHT11", "Measure temperature and humidity", "It provides basic, low-cost environmental data.", "easy"),
    ("Transistor (BJT/MOSFET)", "Amplify or switch electrical signals and power", "A small control current/voltage controls a much larger flow.", "medium"),
    ("Shift Register (74HC595)", "Expand digital output pins", "It takes serial data in and provides parallel output, saving microcontroller pins.", "hard"),
    ("LCD 16x2 Display", "Display text and characters", "It can show 2 lines of 16 characters each.", "medium"),
    ("OLED Display", "Provide high-contrast graphic displays", "Unlike LCDs, OLEDs emit their own light and do not need a backlight.", "medium"),
    ("Buzzer", "Emit an audible tone", "Active buzzers beep with DC voltage, passive ones need PWM for varying tones.", "easy"),
    ("ESP32", "Provide advanced microcontroller processing with built-in Wi-Fi and Bluetooth", "It operates on 3.3V logic and has dual cores.", "hard"),
    ("Arduino Uno", "Serve as a beginner-friendly 5V microcontroller board", "Powered by the ATmega328P, it is the standard for learning.", "easy"),
]

for name, func, exp, diff in components:
    opts = [func, "Convert AC to DC", "Increase overall battery capacity", "Measure pure resistance"]
    add_q(f"What is the primary function of a {name}?", opts, 0, exp, diff)

for name, func, exp, diff in components:
    opts = [name, "Logic Gate", "Transformer", "Microphone"]
    add_q(f"Which component is primarily used to {func.lower()}?", opts, 0, exp, diff)

# Hardware Pins specific
pins = [
    ("PWM", "Pulse Width Modulation", "simulating analog outward voltages with digital pulses", "medium"),
    ("GND", "Ground", "serving as the 0V reference path", "easy"),
    ("VCC", "Voltage Common Collector", "supplying positive power to the circuit", "easy"),
    ("SDA", "Serial Data", "carrying data in I2C communication", "medium"),
    ("SCL", "Serial Clock", "synchronizing data transfers in I2C communication", "medium"),
    ("TX", "Transmit", "sending serial UART data out", "medium"),
    ("RX", "Receive", "receiving serial UART data in", "medium"),
    ("MISO", "Master In Slave Out", "sending data from a peripheral back to the controller in SPI", "hard"),
    ("MOSI", "Master Out Slave In", "sending data from the controller to a peripheral in SPI", "hard"),
]

for short, long, use, d in pins:
    opts = [long, "Pulse Wave Module", "Power Watt Matrix", "Phase Width Modifier"]
    if long not in opts: opts[0] = long 
    add_q(f"What does the pin abbreviation '{short}' heavily used on components stand for?", opts, 0, f"{short} stands for {long}, used for {use}.", "easy" if d=="easy" else "medium")
    
    opts2 = [f"For {use}", "To clear the memory", "To flash the firmware", "To increase current limit"]
    add_q(f"Why must the {short} pin be connected correctly?", opts2, 0, f"The {short} pin is vital for {use}.", d)

# Arduino/Microcontroller Code Context limitations: 100 questions procedurally.
funcs = ["setup()", "loop()", "digitalWrite()", "analogWrite()", "digitalRead()", "analogRead()", "pinMode()", "delay()"]
for f in funcs:
    opts = [f, "begin()", "init()", "run()"]
    if f not in opts: opts[0] = f
    add_q(f"Which common C++ function is `{f}` natively mapped to in the Arduino core?", opts, 0, f"`{f}` is a built-in core function of the Arduino environment.", "easy")

# Fill rest dynamically up to 300 with varying resistance questions (infinite possibilities for math)
attempts = 0
while len(questions) < 300 and attempts < 1000:
    attempts += 1
    # Randomly vary the decimal points and combinations slightly more to avoid dupes
    v = round(random.uniform(3.0, 24.0), 1)
    r = random.choice([10, 220, 330, 470, 1000, 2200, 4700, 10000])
    
    i_ma = (v / r) * 1000
    
    q_text = f"If an LED circuit has a source of {v}V and uses a {r}Ω resistor (ignoring LED forward voltage), what is the rough current in mA?"
    opts = [f"{i_ma:.1f} mA", f"{i_ma*10:.1f} mA", f"{i_ma/10:.1f} mA", f"{v+r} mA"]
    
    if v >= 12: diff = "hard"
    elif r > 1000: diff = "medium"
    else: diff = "easy"
        
    add_q(q_text, opts, 0, f"Ohm's Law: I = V/R. {v}V / {r}Ω = {v/r}A, which is {i_ma:.1f}mA.", diff)
    
    if len(questions) >= 300: break

dart_code = """import 'package:flutter/material.dart';

enum QuizDifficulty { easy, medium, hard }

class QuizModel {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  final int points;
  final QuizDifficulty difficulty;

  QuizModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    required this.difficulty,
    this.points = 100,
  });

  static final List<QuizModel> electronicQuizzes = [
"""

for c, q_item in enumerate(questions):
    if c >= 300:
        break
    dart_code += "    QuizModel(\n"
    dart_code += f"      id: '{q_item['id']}',\n"
    
    q_text_safe = str(q_item['question']).replace("'", "\\'")
    dart_code += f"      question: '{q_text_safe}',\n"
    
    opts_str = ""
    for o in q_item['options']:
        safe_o = str(o).replace('"', '').replace("'", "\\'")
        opts_str += f"'{safe_o}', "
    
    dart_code += f"      options: [{opts_str}],\n"
    dart_code += f"      correctAnswerIndex: {q_item['correctAnswerIndex']},\n"
    
    exp_text_safe = str(q_item['explanation']).replace("'", "\\'")
    dart_code += f"      explanation: '{exp_text_safe}',\n"
    dart_code += f"      difficulty: QuizDifficulty.{q_item['difficulty']},\n"
    dart_code += "    ),\n"

dart_code += "  ];\n}\n"

with open("lib/models/quiz_model.dart", "w", encoding="utf-8") as f:
    f.write(dart_code)

final_len = min(len(questions), 300)
print(f"Generated {final_len} questions!")

