Table table; //this is my spreadhseet

void setup() {
  size(1200, 820);
  pixelDensity(1);
  table = loadTable("steps.csv", "header");
  println("Rows loaded: " + table.getRowCount());

  //Test case
  Footstep test = new Footstep(100, 100, "24-Aug-2026", 4500, 2.0, 45);
  println("footprints: " + test.count);
  println("size: " + test.footSize);
  println("brightness: " + test.shade);
}

void draw(){
  background(22, 24, 38);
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
}
