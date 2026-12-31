import sounddevice as sd
from scipy.io.wavfile import write
from speechbrain.inference.speaker import SpeakerRecongnition
import os

SAMPLE_RATE = 16000
DURATION = 5

VOICE_FOLDER = "voices"

verification = SpeakerRecongnition.from_hparams(
    source="speechbrain/spkrec-ecapa-voxceleb",
    savedir="pretrained_ecape"

)

print(" speak now...")
audio = sd.rec(
    int(DURATION*SAMPLE_RATE),
    samplerate=SAMPLE_RATE,
    channels=1,
    dtype="int16"
)
sd.wait()
write(
    "live_voice.wav",
    SAMPLE_RATE,
    audio
)
print("Recording completed")

best_person = None
best_score = -999
for filename in os.listdir(VOICE_FOLDER):
    if filename.lower().endswith(".wav"):
        person_name=os.path.splitext(filename)[0]
        registered_voice  = os.path.join(
            VOICE_FOLDER,
            filename
        )

        score, prediction = verification.verify_files(
            registered_voice,
            "live_voice.wav"
        )
        score_value = float(score)

        print(
            f"{person_name} → score: {score_value:.4f}"
        )

        if score_value > best_score:
            best_score = score_value
            best_person = person_name

# -----------------------------
# RESULT
# -----------------------------

THRESHOLD = 0.25

if best_score >= THRESHOLD:

    print("\n🎯 Voice Detected!")
    print("Person:", best_person)
    print("Similarity Score:", best_score)

else:

    print("\n❌ Unknown Voice")
    print("Similarity Score:", best_score)
