"""Human-readable interpretation helpers for YAMNet AudioSet predictions.

These are lightweight labels over model predictions, not a second ML model.
They must never be treated as confirmation of an emergency or diagnosis.
"""

from typing import Any


SOUND_GROUPS = {
    "Human voice": ("speech", "conversation", "narration", "shout", "screaming", "crying", "laughter", "bab", "whisper", "singing"),
    "Animal": ("dog", "bark", "cat", "meow", "bird", "chirp", "cow", "moo", "animal", "insect"),
    "Transport": ("vehicle", "car", "truck", "bus", "motorcycle", "engine", "horn", "siren", "train", "aircraft", "helicopter"),
    "Alarm / alert": ("alarm", "smoke detector", "fire alarm", "warning signal", "siren", "beep"),
    "Impact / breakage": ("glass", "shatter", "breaking", "crash", "bang", "impact", "knock", "door slam"),
    "Weather / nature": ("thunder", "rain", "wind", "water", "wave", "fire", "wind noise"),
    "Music": ("music", "musical", "instrument", "guitar", "piano", "drum", "singing"),
    "Household / environment": ("fan", "vacuum", "machine", "appliance", "typing", "keyboard", "footstep", "clapping"),
}

POTENTIAL_ALERT_TERMS = (
    "alarm", "siren", "smoke detector", "glass", "shatter", "breaking",
)


def interpret_predictions(predictions: list[dict[str, Any]]) -> dict[str, Any]:
    """Return cautious, user-friendly context based on top YAMNet labels."""
    first = predictions[0] if predictions else {}
    detected = str(first.get("sound", "Unknown"))
    confidence = float(first.get("confidence", 0) or 0)
    normalized = detected.lower()

    category = "Other sound"
    for group, terms in SOUND_GROUPS.items():
        if any(term in normalized for term in terms):
            category = group
            break

    if confidence >= 70:
        confidence_label = "High model confidence"
        explanation = "The model found a relatively strong match for this sound label."
    elif confidence >= 40:
        confidence_label = "Moderate model confidence"
        explanation = "The model found a possible match; listen to the recording to verify it."
    else:
        confidence_label = "Low model confidence"
        explanation = "The model is uncertain. Background noise or overlapping sounds may affect the result."

    possible_alert = any(term in normalized for term in POTENTIAL_ALERT_TERMS)
    if possible_alert:
        alert_level = "Review promptly"
        alert_message = (
            "A sound label associated with an alarm, siren, or breakage was detected. "
            "Check the original recording and your surroundings. This result does not confirm danger."
        )
    else:
        alert_level = "Informational"
        alert_message = "No alarm-like label was identified among the top prediction. This does not guarantee that the environment is safe."

    alternatives = [
        {"sound": str(item.get("sound", "Unknown")), "confidence": round(float(item.get("confidence", 0) or 0), 2)}
        for item in predictions[1:4]
    ]

    return {
        "category": category,
        "confidence_label": confidence_label,
        "explanation": explanation,
        "alert_level": alert_level,
        "alert_message": alert_message,
        "possible_alert_sound": possible_alert,
        "alternative_interpretations": alternatives,
        "safety_disclaimer": "SoundSense provides AI-assisted sound labels, not emergency monitoring. Do not rely on it as a safety or security system.",
    }
