Table table; //this is my spreadhseet

ArrayList<Footstep> footsteps = new ArrayList<Footstep>(); //one footstep object per day
int[] monthTotal = new int[5]; //all the steps in each month added up
int[] monthDays = new int[5]; //hoow many days of data each month has
String[] shortNames = {"Aug", "Sep", "Oct", "Nov", "Dec"}; //this is for the excel sheet
String[] longNames = {"August", "September", "October", "November", "December"};
int[] daysInMonth  = {31, 30, 31, 30, 31};
int[] firstWeekday = {5, 1, 3, 6, 1};
int[] pageX = {40, 430, 820, 40, 430};
int[] pageY = {80, 80, 80, 450, 450};
int cellW = 44;
int cellH = 44;
int pageW = 340;
int pageH = 350;

void setup() {
  fullScreen();
  pixelDensity(1);
  table = loadTable("steps.csv", "header");
  println("Rows loaded: " + table.getRowCount());
  for (int day = 0; day < table.getRowCount(); day++) {
    TableRow r = table.getRow(day);
    String date = r.getString("date");                        // e.g. "24-Aug-2026"
    int steps = int(r.getString("steps").replace(",", ""));   // remove commas like "2,579"
    float distance = r.getFloat("distance");
    float active = r.getFloat("active");
    int dayOfMonth = int(date.substring(0, 2));
    int m = findMonth(date.substring(3, 6));
    int square = firstWeekday[m] + dayOfMonth - 1;
    int col = square % 7;
    int row = square / 7;
    float x = pageX[m] + 16 + col * cellW + cellW/2;
    float y = pageY[m] + 76 + row * cellH + cellH/2;
    footsteps.add(new Footstep(x, y, date, steps, distance, active));
    monthTotal[m] = monthTotal[m] + steps;
    monthDays[m] = monthDays[m] + 1;
  }
  println("Days made: " + footsteps.size());   // should say 100
}

void draw() {
  background(22, 24, 38);
  float zoom = min(width / 1200.0, height / 820.0);
  translate((width - 1200 * zoom) / 2, (height - 820 *zoom) / 2);
   scale(zoom);
  for (int m = 0; m < 5; m++) {
    drawPage(m);
  }
  for (Footstep f : footsteps) {
    f.display();
  }
}

int findMonth(String name) {
  for (int i = 0; i < 5; i++) {
    if (shortNames[i].equals(name)) {
      return i;
    }
  }
  return 0;
}

void drawPage(int m) {
  int px = pageX[m];
  int py = pageY[m];
  int average = 0;
  if (monthDays[m] > 0) {
    average = monthTotal[m] / monthDays[m];
  }
  noStroke();
  fill(34, 37, 56);
  rect(px, py, pageW, pageH, 18);
  fill(stepColour(average));
  rect(px, py, pageW, 50, 18, 18, 0, 0);
  fill(22, 24, 38);
  textAlign(CENTER, CENTER);
  textSize(20);
  text(longNames[m], px + pageW/2, py + 27);
  textSize(11);
  textAlign(RIGHT, CENTER);
  text("avg " + average + " steps", px + pageW - 14, py + 38);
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
  class Footstep {
    float x, y;
    String date;
    int steps;
    float distance;
    float active;
    int count; //this is for how many footprints need to be drawn
    float footSize; //this is how big it will be (calculated using the distance)
    float shade; //how bright the footstep will be (based on activity time)

    Footstep(float x, float y, String date, int steps, float distance, float active) {
      this.x = x; // this.x is the field,  x is the paramente since they have the same name it is used to distinguish between them
      this.y = y;
      this.date = date;
      this.steps = steps;
      this.distance = distance;
      this.active = active;

      count = steps / 2000 + 1;  //this is 1 footprint per 2000 steps
      footSize = map(distance, 0, 9, 0.8, 1.1); //map is a sliding scale
      shade = map(active, 0, 220, 150, 255);
    }

    void display() {
      for (int i=0; i < count; i++) {
        float fx = x - 11 + (i% 3) *11; //works out the footprints x position, *11 is used to give the coulmns 11 pixels apart
        ;
        float fy = y - 13 + (i/3)*10; //works out the footprints y position
        drawFoot(fx, fy); //calls the method
      }
    }

    void drawFoot(float fx, float fy) {
      float s = footSize;
      noStroke();
      fill(stepColour(steps), shade);
      ellipse(fx, fy + 2 *s, 7*s, 9*s);
      ellipse(fx - 2.5 * s, fy - 4 * s, 2.5 * s, 2.5 * s);  // toes
      ellipse(fx, fy - 5 * s, 2.5 * s, 2.5 * s);
      ellipse(fx + 2.5 * s, fy - 4 * s, 2.5 * s, 2.5 * s);
    }
  }

  // picking a colour for the step count
  color stepColour(int steps) {
    if (steps <= 2000) {
      return color(239, 71, 111); //this will be red
    } else if (steps <= 5000) {
      return color(255, 146, 76); //this is will be orange
    } else if (steps <= 8000) {
      return color(255, 214, 10); //this will be yellow
    } else {
      return color(6, 214, 160);
    }
  }
