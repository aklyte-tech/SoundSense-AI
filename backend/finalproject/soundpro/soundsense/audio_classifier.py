import tensorflow as tf
import tensorflow_hub as hub
import pandas as pd
import librosa
import os

# Load YAMNet model only once
yamnet_model = hub.load(
    "https://tfhub.dev/google/yamnet/1"
)

print("YAMNet Model Loaded Successfully")


# Load AudioSet class names
class_map_url = (
    "https://raw.githubusercontent.com/"
    "tensorflow/models/master/research/audioset/"
    "yamnet/yamnet_class_map.csv"
)

class_map_path = tf.keras.utils.get_file(
    "yamnet_class_map.csv",
    class_map_url
)

class_names = pd.read_csv(class_map_path)


def analyze_audio(audio_path):

    # Load audio as 16 kHz mono
    waveform, sample_rate = librosa.load(
        audio_path,
        sr=16000,
        mono=True
    )

    if len(waveform) == 0:
        raise ValueError("Empty audio recording")

    duration = len(waveform) / sample_rate

    # YAMNet prediction
    scores, embeddings, spectrogram = yamnet_model(
        waveform
    )

    # Calculate mean scores
    mean_scores = tf.reduce_mean(
        scores,
        axis=0
    )

    # Get top 10 predictions
    top_10 = tf.argsort(
        mean_scores,
        direction="DESCENDING"
    )[:10]

    results = []

    for index in top_10:

        index = int(index)

        results.append({
            "Sound": str(
                class_names.iloc[index]["display_name"]
            ),
            "Confidence": round(
                float(mean_scores[index]) * 100,
                2
            )
        })

    return {
        "duration": round(duration, 2),
        "sample_rate": sample_rate,
        "results": results,
        "detected_sound": results[0]["Sound"],
        "confidence": results[0]["Confidence"]
    }