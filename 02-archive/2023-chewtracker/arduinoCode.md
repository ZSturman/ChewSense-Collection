``` #include <SD.h>

const int chipSelect = 10;   // SD card CS pin
const int micPin = A0;      // Microphone OUT pin
File audioFile;

int silenceCount = 0;
bool isRecording = false;

void setup() {
  Serial.begin(9600);

  // Initialize the SD card
  if (!SD.begin(chipSelect)) {
    Serial.println("Card initialization failed!");
    return;
  }
}

void loop() {
  int audioValue = analogRead(micPin);
  
  if(audioValue > YOUR_THRESHOLD) {  // Replace YOUR_THRESHOLD with a suitable value
    if(!isRecording) {
      // Start recording
      audioFile = SD.open("audio.txt", FILE_WRITE);
      if(!audioFile) {
        Serial.println("Error opening audio.txt");
        return;
      }
      isRecording = true;
    }

    audioFile.println(audioValue);
    silenceCount = 0; // Reset silence counter when noise is detected
  } else if(isRecording) {
    silenceCount++;

    if(silenceCount >= 300) {  // 3 seconds (300 x 10ms)
      // Stop recording
      audioFile.close();
      isRecording = false;
      silenceCount = 0;
    }
  }

  delay(10); // Sample every 10 ms
} ```
