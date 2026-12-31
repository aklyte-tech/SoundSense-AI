from django.db import models

class Registration(models.Model):

    name = models.CharField(max_length=25, null=True, blank=True)

    email = models.EmailField(max_length=100, null=True, blank=True)

    password = models.CharField(null=True, blank=True)

    confirm_password = models.CharField(null=True, blank=True)

    phone_number = models.IntegerField(null=True, blank=True)

    dob = models.DateField(null=True, blank=True)

    GN = [
        ('male', 'male'),
        ('female', 'female'),
        ('other', 'other')
    ]

    gender = models.CharField(
        max_length=25,
        null=True,
        blank=True,
        choices=GN
    )


# =========================================================
# SOUND ANALYSIS
# =========================================================

class SoundAnalysis(models.Model):

    user = models.ForeignKey(
        Registration,
        on_delete=models.CASCADE,
        related_name='sound_analyses'
    )

    audio_file = models.FileField(
        upload_to='sound_uploads/'
    )

    uploaded_at = models.DateTimeField(
        auto_now_add=True
    )

    duration = models.FloatField(
        null=True,
        blank=True
    )

    sample_rate = models.IntegerField(
        null=True,
        blank=True
    )

    # Top 10 YAMNet predictions stored as JSON
    predictions = models.JSONField(
        default=list,
        blank=True
    )

    def __str__(self):
        return f"{self.user.email} - {self.audio_file.name}"




class SpeechRecord(models.Model):
    user = models.ForeignKey(
    Registration,
    on_delete=models.CASCADE,
    related_name="speech_records",
    null=True,
    blank=True,)
    CONVERSION_CHOICES = [
        ("voice_to_text", "Voice to Text"),
        ("text_to_voice", "Text to Voice"),
    ]
    conversion_type = models.CharField(max_length=30,choices=CONVERSION_CHOICES)
    input_text = models.TextField(blank=True,null=True)
    audio_file = models.FileField(upload_to="speech_records/",blank=True,null=True)
    output_audio = models.FileField(upload_to="generated_voice/",blank=True,null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    def __str__(self):
        return f"{self.conversion_type} - {self.created_at}"

class VoiceRecording(models.Model):
    user = models.ForeignKey(
        Registration,
        on_delete=models.CASCADE,
        related_name="voice_recording",
        null=True,
        blank=True,)

    audio_file = models.FileField(
        upload_to='voice_recordings/'
    )

    duration = models.FloatField(
        null=True,
        blank=True
    )

    sample_rate = models.IntegerField(
        null=True,
        blank=True
    )

    detected_sound = models.CharField(
        max_length=200,
        blank=True
    )

    confidence = models.FloatField(
        null=True,
        blank=True
    )

    classification_results = models.JSONField(
        default=list,
        blank=True
    )

    created_at = models.DateTimeField(
        auto_now_add=True
    )

    def _str_(self):
        return f"Voice Recording {self.id}"    



class AnnouncementRecord(models.Model):
    user = models.ForeignKey(Registration,on_delete=models.CASCADE,related_name="announcements",null=True,blank=True,)
    audio_file = models.FileField(upload_to='announcements/recordings/')
    transcription = models.TextField(blank=True,null=True)
    summary = models.TextField(blank=True,null=True)
    voice_file = models.FileField(upload_to='announcements/voice_outputs/',blank=True,null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    class Meta:
        ordering = ['-created_at']
    def __str__(self):
        return f"Announcement {self.id}"