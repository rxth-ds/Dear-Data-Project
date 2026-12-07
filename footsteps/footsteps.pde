// Dear Data 100 - my walking for 100 days (24 Aug - 1 Dec 2026)
// every day is a footstep object and it gets drawn on its date in the calendar
// steps = how many footprints + the colour, distance = how big, active time = how bright

Table table; //this is my spreadsheet
ArrayList<Footstep> footsteps = new ArrayList<Footstep>(); //one footstep object per day
int[] monthTotal = new int[5]; //all the steps in each month added up
int[] monthDays = new int[5]; //how many days of data each month has
String[] shortNames = {"Aug", "Sep", "Oct", "Nov", "Dec"}; //this is for the excel sheet (has to match the dates)
String[] longNames = {"August", "September", "October", "November", "December"};
int[] daysInMonth  = {31, 30, 31, 30, 31};
int[] firstWeekday = {5, 1, 3, 6, 1}; //which column the 1st of the month starts on (monday is 0)
int[] pageX = {40, 430, 820, 40, 430};
int[] pageY = {80, 80, 80, 450, 450};
int cellW = 44;
int cellH = 44;
int pageW = 340;
int pageH = 350;
int timer = 0; //this counts the frames for the animation

void setup() {
  fullScreen();
  pixelDensity(1);
  table = loadTable("steps.csv", "header");
  println("Rows loaded: " + table.getRowCount());

  for (int day = 0; day < table.getRowCount(); day++) {
    TableRow r = table.getRow(day);
    String date = r.getString("date");
    int steps = int(r.getString("steps").replace(",", "")); //gets rid of the commas so it can be a number
    float distance = r.getFloat("distance");
    float active = r.getFloat("active");

    int dayOfMonth = int(date.substring(0, 2));
    int m = findMonth(date.substring(3, 6));
    int square = firstWeekday[m] + dayOfMonth - 1;
    int col = square % 7; //the remainder is the day of the week
    int row = square / 7; //this gives which week it is in
    float x = pageX[m] + 16 + col * cellW + cellW/2;
    float y = pageY[m] + 76 + row * cellH + cellH/2;

    footsteps.add(new Footstep(x, y, date, steps, distance, active, day)); //this makes the object and adds it to the list
    monthTotal[m] = monthTotal[m] + steps;
    monthDays[m] = monthDays[m] + 1;
  }
  println("Days made: " + footsteps.size());
}

void draw() {
  background(22, 24, 38);
  timer = timer + 1;

  //this makes it fit my screen and puts it in the middle
  float zoom = min(width / 1200.0, height / 820.0);
  translate((width - 1200 * zoom) / 2, (height - 820 * zoom) / 2);
  scale(zoom);

  for (int m = 0; m < 5; m++) {
    drawPage(m);
  }
  drawTitle();
  drawKey(820, 450);

  //footsteps are drawn last so they go on top of the pages
  for (Footstep f : footsteps) {
    f.move();
    f.display();
  }
}

//this method returns a value, it turns "Aug" into 0 up to "Dec" into 4
int findMonth(String name) {
  for (int i = 0; i < 5; i++) {
    if (shortNames[i].equals(name)) {
      return i;
    }
  }
  return 0;
}

//this method returns a value, it picks the colour for the step count
color stepColour(int steps) {
  if (steps <= 2000) {
    return color(239, 71, 111);  //this will be red
  } else if (steps <= 5000) {
    return color(255, 146, 76);  //this will be orange
  } else if (steps <= 8000) {
    return color(255, 214, 10);  //this will be yellow
  } else {
    return color(6, 214, 160);   //this will be green
  }
}

void drawPage(int m) {
  int px = pageX[m];
  int py = pageY[m];
  int average = 0;
  if (monthDays[m] > 0) { //so it doesnt divide by zero
    average = monthTotal[m] / monthDays[m];
  }

  noStroke();
  fill(34, 37, 56);
  rect(px, py, pageW, pageH, 18);
  fill(stepColour(average)); //the header colour is the month's average
  rect(px, py, pageW, 50, 18, 18, 0, 0);
  fill(22, 24, 38);
  textAlign(CENTER, CENTER);
  textSize(20);
  text(longNames[m], px + pageW/2, py + 27);
  textSize(11);
  textAlign(RIGHT, CENTER);
  text("avg " + average + " steps", px + pageW - 14, py + 38);

  //the binder rings at the top
  for (int i = 0; i < 5; i++) {
    float rx = px + 50 + i * 60;
    stroke(200);
    strokeWeight(4);
    line(rx, py - 10, rx, py + 8);
    noStroke();
    fill(22, 24, 38);
    ellipse(rx, py + 10, 9, 9);
  }
  strokeWeight(1);

  String[] letters = {"M", "T", "W", "T", "F", "S", "S"};
  for (int col = 0; col < 7; col++) {
    float cx = px + 16 + col * cellW;
    fill(150);
    textAlign(CENTER, CENTER);
    textSize(11);
    text(letters[col], cx + cellW/2, py + 66);
  }

  //the date numbers, same maths as in setup so they line up
  for (int d = 1; d <= daysInMonth[m]; d++) {
    int square = firstWeekday[m] + d - 1;
    float cx = px + 16 + (square % 7) * cellW;
    float cy = py + 76 + (square / 7) * cellH;
    fill(255, 45);
    textAlign(RIGHT, TOP);
    textSize(9);
    text(d, cx + cellW - 3, cy + 1);
  }
}

void drawTitle() {
  textAlign(CENTER, CENTER);
  fill(255);
  textSize(24);
  text("100 days of walking", 600, 30); //600 is the middle
  fill(150);
  textSize(13);
  text("24 Aug - 1 Dec 2026, one square is one day", 600, 56);
}

void drawKey(int kx, int ky) {
  noStroke();
  fill(34, 37, 56);
  rect(kx, ky, pageW, pageH, 18);

  fill(255);
  textAlign(LEFT, CENTER);
  textSize(18);
  text("How to read it", kx + 24, ky + 32);

  String[] names = {"up to 2,000 steps", "2,001 - 5,000 steps", "5,001 - 8,000 steps", "over 8,000 steps"};
  int[] examples = {1000, 4000, 7000, 12000}; //one example for each colour so it uses my stepColour method
  for (int i = 0; i < 4; i++) {
    float rowY = ky + 80 + i * 40;
    fill(stepColour(examples[i]));
    ellipse(kx + 40, rowY, 16, 16);
    fill(210);
    textSize(14);
    text(names[i], kx + 62, rowY);
  }

  fill(150);
  textSize(13);
  text("1 footprint = 2,000 steps", kx + 24, ky + 250);
  text("bigger = walked further   ·   brighter = more active", kx + 24, ky + 274);
  text("page colour = that month's average", kx + 24, ky + 298);
}

//press any key and the animation plays again
void keyPressed() {
  timer = 0;
  for (Footstep f : footsteps) {
    f.x = -40;
  }
}

//this is my class, each object is one day and it stores the data and draws it
class Footstep {
  //the fields
  float x, y;
  float targetX;
  int delay;
  String date;
  int steps;
  float distance;
  float active;
  int count;
  float footSize;
  float shade;

  //the constructor, this runs every time a new footstep is made
  Footstep(float x, float y, String date, int steps, float distance, float active, int day) {
    targetX = x;
    this.x = -40; //starts off the screen
    this.y = y;
    delay = day * 5; //each day goes 5 frames after the one before
    this.date = date;
    this.steps = steps;
    this.distance = distance;
    this.active = active;

    //this is where the data gets turned into the drawing
    count = steps / 2000 + 1;                  //this is 1 footprint per 2000 steps
    footSize = map(distance, 0, 9, 0.8, 1.1);  //map is a sliding scale (further = bigger)
    shade = map(active, 0, 220, 150, 255);     //more active time = brighter
  }

  void move() {
    if (timer > delay && x < targetX) {
      x = x + 12;
      if (x > targetX) {
        x = targetX; //this stops it exactly on its date
      }
    }
  }

  void display() {
    if (timer <= delay) {
      return; //not its turn yet so it doesnt get drawn
    }
    //works out where each footprint goes (i % 3 is the column, i / 3 is the row)
    for (int i = 0; i < count; i++) {
      float fx = x - 11 + (i % 3) * 11;
      float fy = y - 13 + (i / 3) * 10;
      drawFoot(fx, fy); //calls the method
    }
  }

  void drawFoot(float fx, float fy) {
    float s = footSize;
    noStroke();
    fill(stepColour(steps), shade); //colour is from the steps, brightness is from the active time
    ellipse(fx, fy + 2 * s, 7 * s, 9 * s);
    ellipse(fx - 2.5 * s, fy - 4 * s, 2.5 * s, 2.5 * s);
    ellipse(fx, fy - 5 * s, 2.5 * s, 2.5 * s);
    ellipse(fx + 2.5 * s, fy - 4 * s, 2.5 * s, 2.5 * s);
  }
}
