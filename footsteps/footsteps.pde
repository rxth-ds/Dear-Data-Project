// Dear Data 100 - my footsteps calendar
// 100 days of walking (24 Aug - 1 Dec 2026), drawn as footprints on 5 calendar pages
// number of footprints = steps, size = distance, brightness = active time

Table table; //this is my spreadsheet

ArrayList<Footstep> footsteps = new ArrayList<Footstep>(); //one footstep object per day
int[] monthTotal = new int[5]; //all the steps in each month added up
int[] monthDays = new int[5]; //how many days of data each month has
String[] shortNames = {"Aug", "Sep", "Oct", "Nov", "Dec"}; //this is for the excel sheet, matches the dates
String[] longNames = {"August", "September", "October", "November", "December"}; //this is what gets printed on the pages
int[] daysInMonth  = {31, 30, 31, 30, 31}; //how many date numbers each page needs
int[] firstWeekday = {5, 1, 3, 6, 1}; //which column the 1st of the month is in (monday = 0)
int[] pageX = {40, 430, 820, 40, 430}; //where each page starts across
int[] pageY = {80, 80, 80, 450, 450}; //where each page starts down (3 on top, 2 below)
int cellW = 44; //width of one date square
int cellH = 44; //height of one date square
int pageW = 340; //width of a page (7 squares + the margins)
int pageH = 350; //height of a page

void setup() {
  fullScreen(); //makes it fill the whole screen
  pixelDensity(1); //keeps it looking the same on every screen
  table = loadTable("steps.csv", "header"); //loads my data, "header" means the first row is the column names
  println("Rows loaded: " + table.getRowCount()); //should say 100
  for (int day = 0; day < table.getRowCount(); day++) { //goes through every row, one day at a time
    TableRow r = table.getRow(day); //gets one row
    String date = r.getString("date"); //e.g. "24-Aug-2026"
    int steps = int(r.getString("steps").replace(",", "")); //removes commas like "2,579" so it can turn into a number
    float distance = r.getFloat("distance"); //km walked
    float active = r.getFloat("active"); //minutes of active time
    int dayOfMonth = int(date.substring(0, 2)); //cuts out the day e.g. "24" -> 24
    int m = findMonth(date.substring(3, 6)); //cuts out the month e.g. "Aug" -> 0
    int square = firstWeekday[m] + dayOfMonth - 1; //which square of the month it lands on
    int col = square % 7; //the remainder gives the column (day of the week)
    int row = square / 7; //whole number division gives the row (which week)
    float x = pageX[m] + 16 + col * cellW + cellW/2; //works out the x position, the middle of the square
    float y = pageY[m] + 76 + row * cellH + cellH/2; //works out the y position, 76 skips the header and the letters
    footsteps.add(new Footstep(x, y, date, steps, distance, active)); //makes the object and adds it to the list
    monthTotal[m] = monthTotal[m] + steps; //adds the steps onto the month's total
    monthDays[m] = monthDays[m] + 1; //counts one more day for that month
  }
  println("Days made: " + footsteps.size()); //should say 100
}

void draw() {
  background(22, 24, 38); //dark navy so the colours stand out
  float zoom = min(width / 1200.0, height / 820.0); //how much to shrink it so 1200 x 820 fits my screen
  translate((width - 1200 * zoom) / 2, (height - 820 * zoom) / 2); //moves it to the middle of the screen
  scale(zoom); //shrinks everything after this line
  for (int m = 0; m < 5; m++) { //draws all 5 pages first
    drawPage(m);
  }
  drawTitle(); //the title at the top
  drawKey(820, 450); //the key, bottom right where a 6th page would go
  for (Footstep f : footsteps) { //then every footstep on top
    f.display();
  }
}

// turns "Aug" into 0, "Sep" into 1 ... "Dec" into 4
int findMonth(String name) {
  for (int i = 0; i < 5; i++) {
    if (shortNames[i].equals(name)) { //.equals compares the letters of the text
      return i;
    }
  }
  return 0; //if nothing matches it just uses august
}

// draws one calendar page, m is the month (0 = aug ... 4 = dec)
void drawPage(int m) {
  int px = pageX[m]; //top left corner of this page
  int py = pageY[m];
  int average = 0;
  if (monthDays[m] > 0) { //stops it dividing by zero if a month has no data
    average = monthTotal[m] / monthDays[m]; //the month's average steps
  }
  noStroke();
  fill(34, 37, 56); //a bit lighter than the background
  rect(px, py, pageW, pageH, 18); //the page, 18 rounds the corners
  fill(stepColour(average)); //header colour is the month's average, same colours as the footsteps
  rect(px, py, pageW, 50, 18, 18, 0, 0); //the header, only the top corners are rounded
  fill(22, 24, 38); //dark text on the bright header
  textAlign(CENTER, CENTER);
  textSize(20);
  text(longNames[m], px + pageW/2, py + 27); //the month name in the middle
  textSize(11);
  textAlign(RIGHT, CENTER);
  text("avg " + average + " steps", px + pageW - 14, py + 38); //the average on the right
  for (int i = 0; i < 5; i++) { //5 binder rings along the top
    float rx = px + 50 + i * 60; //60 pixels apart
    stroke(200);
    strokeWeight(4);
    line(rx, py - 10, rx, py + 8); //the wire
    noStroke();
    fill(22, 24, 38);
    ellipse(rx, py + 10, 9, 9); //the hole
  }
  strokeWeight(1); //puts the line thickness back to normal
  String[] letters = {"M", "T", "W", "T", "F", "S", "S"}; //the days of the week
  for (int col = 0; col < 7; col++) {
    float cx = px + 16 + col * cellW; //left edge of the column
    fill(150);
    textAlign(CENTER, CENTER);
    textSize(11);
    text(letters[col], cx + cellW/2, py + 66); //letter in the middle of the column
  }
  for (int d = 1; d <= daysInMonth[m]; d++) { //a date number for every day of the month
    int square = firstWeekday[m] + d - 1; //same maths as in setup so the numbers line up
    float cx = px + 16 + (square % 7) * cellW;
    float cy = py + 76 + (square / 7) * cellH;
    fill(255, 45); //faint white so it doesnt get in the way of the footsteps
    textAlign(RIGHT, TOP);
    textSize(9);
    text(d, cx + cellW - 3, cy + 1); //in the top right corner of the square
  }
}

// the title at the top
void drawTitle() {
  textAlign(CENTER, CENTER);
  fill(255); //white
  textSize(24);
  text("100 days of walking", 600, 30); //600 is the middle of my 1200 wide layout
  fill(150); //grey
  textSize(13);
  text("24 Aug - 1 Dec 2026, one square is one day", 600, 56);
}

// the key, in the empty space where a 6th page would go
void drawKey(int kx, int ky) {
  noStroke();
  fill(34, 37, 56);
  rect(kx, ky, pageW, pageH, 18); //same box as a page so it matches

  fill(255);
  textAlign(LEFT, CENTER);
  textSize(18);
  text("How to read it", kx + 24, ky + 32);

  String[] names = {"up to 2,000 steps", "2,001 - 5,000 steps", "5,001 - 8,000 steps", "over 8,000 steps"};
  int[] examples = {1000, 4000, 7000, 12000}; //one example step count for each colour
  for (int i = 0; i < 4; i++) {
    float rowY = ky + 80 + i * 40; //each row 40 pixels lower
    fill(stepColour(examples[i])); //gets the right colour from my function
    ellipse(kx + 40, rowY, 16, 16); //the colour dot
    fill(210);
    textSize(14);
    text(names[i], kx + 62, rowY); //the words next to it
  }

  fill(150);
  textSize(13);
  text("1 footprint = 2,000 steps", kx + 24, ky + 250);
  text("bigger = walked further   ·   brighter = more active", kx + 24, ky + 274);
  text("page colour = that month's average", kx + 24, ky + 298);
}

// picking a colour for the step count
color stepColour(int steps) {
  if (steps <= 2000) {
    return color(239, 71, 111); //this will be red
  } else if (steps <= 5000) {
    return color(255, 146, 76); //this will be orange
  } else if (steps <= 8000) {
    return color(255, 214, 10); //this will be yellow
  } else {
    return color(6, 214, 160); //this will be green
  }
}

// the class: one footstep object = one day of my data
class Footstep {
  float x, y; //where the day is on the screen
  String date;
  int steps;
  float distance;
  float active;
  int count; //this is for how many footprints need to be drawn
  float footSize; //this is how big it will be (calculated using the distance)
  float shade; //how bright the footstep will be (based on activity time)

  Footstep(float x, float y, String date, int steps, float distance, float active) {
    this.x = x; //this.x is the field, x is the parameter, since they have the same name it is used to tell them apart
    this.y = y;
    this.date = date;
    this.steps = steps;
    this.distance = distance;
    this.active = active;

    count = steps / 2000 + 1; //this is 1 footprint per 2000 steps, +1 so every day has at least one
    footSize = map(distance, 0, 9, 0.8, 1.1); //map is a sliding scale, further walked = bigger
    shade = map(active, 0, 220, 150, 255); //more active time = brighter
  }

  void display() {
    for (int i = 0; i < count; i++) { //draws one footprint each time round
      float fx = x - 11 + (i % 3) * 11; //works out the footprints x position, the columns are 11 pixels apart
      float fy = y - 13 + (i / 3) * 10; //works out the footprints y position, the rows are 10 pixels apart
      drawFoot(fx, fy); //calls the method
    }
  }

  void drawFoot(float fx, float fy) {
    float s = footSize; //shorter name for the size
    noStroke();
    fill(stepColour(steps), shade); //colour from the steps, brightness from the active time
    ellipse(fx, fy + 2 * s, 7 * s, 9 * s); //the foot
    ellipse(fx - 2.5 * s, fy - 4 * s, 2.5 * s, 2.5 * s); //toes
    ellipse(fx, fy - 5 * s, 2.5 * s, 2.5 * s);
    ellipse(fx + 2.5 * s, fy - 4 * s, 2.5 * s, 2.5 * s);
  }
}
