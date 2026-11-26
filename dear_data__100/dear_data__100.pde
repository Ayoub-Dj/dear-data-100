import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

// ---------------------------------------------------------------
// Dear Data 100 - my London journeys (100 trips, Oct-Nov 2026)
// Column = day of the week, height = time of day,
// colour = the TfL line I used. Each week sits a little to the right
// inside its day column. Hover a dot to see the journey.


Journey[] journeys;                                   // array of objects
LocalDate firstDay = LocalDate.parse("2026-10-12");   // first Monday of my data

void setup() {
  size(800, 500);
  Table table = loadTable("journeys.csv", "header");

  journeys = new Journey[table.getRowCount()];
  for (int i = 0; i < table.getRowCount(); i++) {
    TableRow row = table.getRow(i);
    journeys[i] = new Journey(
      row.getString("day"),
      row.getString("date"),
      row.getString("origin"),
      row.getString("destination"),
      row.getString("time"),
      row.getString("line")
    );
  }
  println("Journeys loaded: " + journeys.length);
}

void draw() {
  background(255);
  drawGrid();
  drawLegend();

  Journey hovered = null;
  for (int i = 0; i < journeys.length; i++) {
    journeys[i].display();
    if (journeys[i].isMouseOver()) hovered = journeys[i];
  }
  if (hovered != null) hovered.showInfo();
}

// ---------------- the class ----------------
class Journey {
  String day, date, origin, destination, time, line;
  float x, y;
  color c;

  Journey(String day, String date, String origin, String destination,
          String time, String line) {
    this.day = day;
    this.date = date;
    this.origin = origin;
    this.destination = destination;
    this.time = time;
    this.line = line;
    x = calcX();
    y = calcY();
    c = lineColour(line);
  }

  // day column + a small step for each week, so dots don't overlap
  float calcX() {
    String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday",
                     "Friday", "Saturday", "Sunday"};
    int week = (int) (ChronoUnit.DAYS.between(firstDay, LocalDate.parse(date)) / 7);
    for (int i = 0; i < days.length; i++) {
      if (days[i].equals(day)) return 110 + i * 100 - 36 + week * 12;
    }
    return 0;
  }

  // 06:00 at the top, midnight at the bottom
  float calcY() {
    String[] parts = split(time, ':');
    float hours = float(parts[0]) + float(parts[1]) / 60.0;
    return map(hours, 6, 24, 40, height - 30);
  }

  void display() {
    noStroke();
    fill(c, 210);
    // weekend trips are drawn as squares, weekdays as circles
    if (day.equals("Saturday") || day.equals("Sunday")) {
      rectMode(CENTER);
      rect(x, y, 10, 10);
    } else {
      ellipse(x, y, 11, 11);
    }
    if (isMouseOver()) {
      stroke(0);
      noFill();
      ellipse(x, y, 18, 18);
    }
  }

  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < 7;
  }

  void showInfo() {
    String info = day + " " + date + "  " + time + "\n"
                + origin + " -> " + destination + "\n" + line;
    textSize(12);
    textAlign(LEFT, TOP);
    float bx = min(x + 12, width - 230);
    float by = min(y + 12, height - 60);
    noStroke();
    fill(30, 230);
    rectMode(CORNER);
    rect(bx, by, 220, 52, 6);
    fill(255);
    text(info, bx + 8, by + 6);
  }
}

// ---------------- helpers ----------------
color lineColour(String line) {
  if (line.equals("Elizabeth line")) return color(110, 60, 160);
  if (line.equals("Jubilee line"))   return color(134, 143, 152);
  if (line.equals("DLR"))            return color(0, 175, 173);
  if (line.equals("Circle line"))    return color(255, 211, 0);
  return color(0);
}

void drawGrid() {
  String[] labels = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};
  textSize(12);
  textAlign(CENTER);
  fill(80);
  for (int i = 0; i < labels.length; i++) {
    text(labels[i], 110 + i * 100, 25);
  }
  textAlign(RIGHT, CENTER);
  for (int h = 6; h <= 24; h += 3) {
    float y = map(h, 6, 24, 40, height - 30);
    stroke(232);
    line(50, y, width - 20, y);
    fill(120);
    text(nf(h, 2) + ":00", 45, y);
  }
}

void drawLegend() {
  String[] names = {"Elizabeth line", "Jubilee line", "DLR", "Circle line"};
  textSize(11);
  textAlign(LEFT, CENTER);
  noStroke();
  for (int i = 0; i < names.length; i++) {
    float lx = 60 + i * 120;
    fill(lineColour(names[i]));
    ellipse(lx, height - 12, 9, 9);
    fill(80);
    text(names[i], lx + 9, height - 12);
  }
}
