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
