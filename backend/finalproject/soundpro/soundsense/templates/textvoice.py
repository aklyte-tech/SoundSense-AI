from groq import Groq
from playsound3 import playsound
import os

GROQ_API_KEY = os.getenv("GROQ_API_KEY")

client = Groq(api_key=GROQ_API_KEY)

print("Groq API configured successfully!")
print("Groq client initialized successfully!")

# ==========================================
# SELECT VOICE
# ==========================================

print("\nSelect voice:")
print("1. Male")
print("2. Female")

voice_choice = input("Enter your choice (1 or 2): ")

if voice_choice == "1":
    voice = "troy"
    print("Male voice selected.")

elif voice_choice == "2":
    voice = "hannah"
    print("Female voice selected.")

else:
    print("Invalid choice. Using female voice.")
    voice = "hannah"

# ==========================================
# INPUT TEXT
# ==========================================

text = input("\nEnter the text to convert into speech: ")

# ==========================================
# CHECK TEXT LENGTH
# ==========================================

if len(text) > 200:

    print("Error: Text must be 200 characters or less.")

else:

    try:

        print("\nGenerating speech...")

        # ==========================================
        # GENERATE SPEECH
        # ==========================================

        response = client.audio.speech.create(
            model="canopylabs/orpheus-v1-english",
            voice=voice,
            input=text,
            response_format="wav"
        )

        # ==========================================
        # SAVE AUDIO
        # ==========================================

        output_file = "soundsense_speech.wav"

        response.write_to_file(output_file)

        print("\nSpeech generated successfully!")
        print("Audio saved as:", os.path.abspath(output_file))

        # ==========================================
        # PLAY AUDIO
        # ==========================================

        print("\nPlaying speech...")

        playsound(output_file)

        print("Finished.")

    except Exception as e:

        print("\nError occurred:")
        print(e)