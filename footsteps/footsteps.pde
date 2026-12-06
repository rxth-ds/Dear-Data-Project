Table table; //this is my spreadhseet

void setup() {
  size(1000, 600);
  pixelDensity(1);
  table = loadTable("steps.csv", "header");
  println("Rows loaded: " + table.getRowCount());

  //Test case
  Footstep test = new Footstep(100, 100, "24-Aug-2026", 4500, 2.0, 45);
  println("footprints: " + test.count);
  println("size: " + test.footSize);
  println("brightness: " + test.shade);
}

void draw() {
  background(22, 24, 38);
  Footstep quiet  = new Footstep(400, 400, "quiet",  1000,  1.0, 10);
  Footstep normal = new Footstep(600, 400, "normal", 7000,  4.0, 90);
  Footstep busy   = new Footstep(800, 400, "busy",   16000, 8.0, 200);
  quiet.display();
  normal.display();
  busy.display();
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
