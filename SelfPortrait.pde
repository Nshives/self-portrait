
//Global Varibles
PImage origImg; //the full size image
PImage sampleImg; // the shrunk down version for sampling
int[] gridColors; //array that will store the color at each grid pos
int gridResolutionX = 100; // controls how many places we sample for color
int gridResolutionY = 100;
float sizeMult = 4.0; // controls how big out boxes are scales
// arrays that define the shape we are using as a mask for where the cross hatching effect should appear
float[] maskVX = {303,314,333,358,384,421,383,328,295,275,236,207,173,166,132,103,79,56,26,17,56,87,130,168,221,297,394,457,504,556,570,592,590,640,692,724,795,800};
float[] maskVY = {796,767,727,698,672,657,628,662,660,630,582,544,509,456,435,423,394,397,344,275,198,146,109,97,70,65,63,87,138,218,280,347,428,482,516,489,530,800};
PFont font; //the font for the text





public void settings() {
  size(800, 800);
}

void setup() {
  origImg = loadImage("SelfPortrait.jpg");
  sampleImg = origImg.copy();
  sampleImg.resize(gridResolutionX, gridResolutionY); //resize image to same size as desired grid so each pixel is one grid space
  colorMode(HSB, 360, 100, 100); //could switch this back to rgb was remnant of old test
  gridColors = new int[gridResolutionX * gridResolutionY]; //sets color array size to have 10,000 slots, one for each grid space
  fillDominantColorArray(); //fills the color array
  font = createFont("/Users/nevanshively/Library/Fonts/Nevera-Regular.otf", 128); //adds our font
}

void draw() {
  //image(origImg, 0, 0, width, height);
  
  drawShapes();
  drawHatching();
  //image(maskLayer, 0, 0);
  beginShape();
  strokeWeight(5);
  stroke(206, 30, 100);
  noFill();
  vertex(475, 279);
  bezierVertex(554, 217, 554, 369, 493, 402);
  endShape();
  beginShape();
  vertex(295, 665);
  vertex(320, 660);
  vertex(486, 495);
  vertex(487, 437);
  endShape();
  beginShape();
  vertex(298, 335);
  bezierVertex(302, 337, 222, 317, 196, 358);
  endShape();
  beginShape();
  vertex(128, 426);
  bezierVertex(128, 395, 149, 389, 155, 394);
  endShape();
  beginShape();
  vertex(115, 225);
  bezierVertex(117, 238, 53, 38, 267, 207);
  endShape();
  beginShape();
  vertex(97, 256);
  bezierVertex(103, 262, -50, 207, 89, 415);
  endShape();
  beginShape();
  vertex(540, 185);
  bezierVertex(534, 191, 504, 17, 228, 68);
  endShape();
  beginShape();
  vertex(191, 419);
  vertex(200, 510);
  vertex(253, 496);
  endShape();
  beginShape();
  vertex(393, 636);
  vertex(494, 746);
  endShape();
  beginShape();
  vertex(574, 463);
  vertex(714, 536);
  endShape();
  ellipseMode(CENTER);
  fill(0, 0, 100);
  ellipse(169, 430, 20, 20);
  ellipse(260, 374, 20, 20);

  textSize(5);
  textFont(font);
  pushMatrix();
  translate(25, 769);
  scale(0.2);
  text("Nevan Shively", 0, 0);
  popMatrix();
  //displayMousePos();
  save("SU26_NevanShively_A1.png");
  noLoop();
  
}

//function used to sample every pixel of the grid and add its value to the array
void fillDominantColorArray() {
  for (int y = 0; y < gridResolutionY; y++) {
    for (int x = 0; x < gridResolutionX; x++) {
      int index = y * gridResolutionX + x; //converts xy point to single index for array
      gridColors[index] = sampleImg.get(x, y);  //stores the packaged color sampled at the xy coord in gridColors at the index
    }
  }
}

void drawShapes() {
  rectMode(CENTER);
  float cellW = width / float(gridResolutionX);
  float cellH = height / float(gridResolutionY);
  noStroke();

  //creates and fills an array of numbers 0-9999
  int[] indices = new int[gridResolutionX * gridResolutionY];
  for (int i = 0; i < indices.length; i++) {
    indices[i] = i;
  }
  //scrambles the order of the numbers so that overlap gives a cool effect
  for (int i = indices.length - 1; i > 0; i--) {
    int j = (int)random(0, i + 1);
    int temp = indices[i];
    indices[i] = indices[j];
    indices[j] = temp;
  }

  for (int idx : indices) {
    int y = idx / gridResolutionX; //takes index and gets the Y coordinate from it
    int x = idx % gridResolutionX; //takes index and gets the X coordinate from it
    int index = y * gridResolutionX + x;
    fill(gridColors[index], 150); //sets the fill to the sampled color
    float cx = x * cellW + cellW * 0.5;
    float cy = y * cellH + cellH * 0.5;
    rect(cx, cy, cellW * sizeMult, cellH * sizeMult); //creates the rectangle at the x and y location of the grid, makes it the size of the cel multiplied by the multiplier
  }
  rectMode(CORNER);
}

float getLuminance(float x, float y) {
  int imgX = constrain((int)map(x, 0, width, 0, gridResolutionX), 0, gridResolutionX - 1); 
  //map tales a number from one range and translates to a different one so this takes x within the range 0 to width and translates it to the range between 0 and gridResolutionX
  //then contrains this value between 0 and gridResolution - 1 to make sure its on the screen
  int imgY = constrain((int)map(y, 0, height, 0, gridResolutionY), 0, gridResolutionY - 1);
  int col = gridColors[imgY * gridResolutionX + imgX];
  float r = (col >> 16) & 0xFF;
  float g = (col >> 8) & 0xFF;
  float b = col & 0xFF;
  return 0.299*r + 0.587*g + 0.114*b; // equation to get weighted average of 3 color channels to get a perceived brightness value
}

void drawHatching() {
  strokeWeight(1);
  stroke(206, 206, 100, 65);

  float L1 = 0;
  float L2 = 50;
  float L3 = 100;
  float minStep = 8;
  float maxStep = 40;

  //outer loop picks a diagonal line(different intersections on left or top of screen)
  //inner loop moves along that line and asks if the point is dark enough, if it is not in the masked out area, and how dense the hatching should be at that area
  //it then draws the line if those parameters are met.

  for (float c = -(height - 1); c < width; c += minStep) {
    //find where enter canvas
    float startX = max(0, c);
    float startY = max(0, -c);

    for (float x = startX, y = startY; x < width && y < height; x+=2, y+=2) {
      float lum = getLuminance(x, y);
      if (lum >= L3) continue;
      if (!insideMask(x, y)) continue;


      float localStep;
      if (lum < L1) {
        localStep = minStep;
      } else {
        localStep = map(lum, L1, L2, minStep, maxStep);
      }
      if (abs(c % localStep) < minStep) {
        line(x, y, x + 2, y + 2);
      }
    }
  }

  //same logic for other direction lines

  for (float d = 0; d < width + height; d += minStep) {
    float startX = (d < height) ? 0 : d - height + 1;
    float startY = min(d, height - 1);

    for (float x = startX, y = startY; x < width && y >=0; x += 2, y -= 2) {
      float lum = getLuminance(x, y);
      if (lum >= L3) continue;
      if (!insideMask(x, y)) continue;

      //draws the lines, changes how far it steps between draws according to the density
      float localStep;
      if (lum < L2) {
        localStep = minStep;
      } else {
        localStep = map(lum, L2, L3, minStep, maxStep);
      }
      if (abs(d % localStep) < minStep) {
        line(x, y, x + 2, y - 2);
      }
    }
  }
}

//uses a raycasting algorithm claude gave me which basically shoots a ray starught to the left, it then counts how many times it passes through the edges of a polygon, if its an odd number you're inside if its even you're outside
boolean insideMask(float x, float y) {
  int n = maskVX.length;
  boolean inside = false;
  int previous = n - 1;
  for (int current = 0; current < n; current++) {
    if (((maskVY[current] > y) != (maskVY[previous] > y)) &&
        (x < (maskVX[previous] - maskVX[current]) * (y - maskVY[current]) / (maskVY[previous] - maskVY[current]) + maskVX[current])) {
      inside = !inside;
    }
    previous = current;
  }
  return inside;
}


void displayMousePos() {
  fill(0);
  textSize(14);
  text(mouseX + ", " + mouseY, 10, 20);
}

