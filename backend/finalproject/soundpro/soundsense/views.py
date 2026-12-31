from django.shortcuts import render
from .import models
from django.shortcuts import render, redirect, HttpResponse
from django.contrib.auth.models import User
from django.contrib import messages
from .models import Registration
from django.shortcuts import render, redirect, get_object_or_404
from django.http import JsonResponse
from django.views.decorators.http import require_POST

def index(request):
    return render(request,'index.html')

def register(request):
    if request.method=='POST':
        name=request.POST.get('username')
        email=request.POST.get('email')
        phone=request.POST.get('phone')
        dob=request.POST.get('dob')
        gender=request.POST.get('gender')
        password=request.POST.get('password')
        confirm_password=request.POST.get('confirm_password')
        if models.Registration.objects.filter(email=email) .exists():
            return HttpResponse("user already exist")
        else:
            user=models.Registration(name=name,email=email,phone_number=phone,dob=dob,gender=gender,password=password,confirm_password=confirm_password)
            user.save()
            return HttpResponse("<script> alert('Registration successfully completed');window.location.href='/login';</script>")
    return render(request, 'register.html')

def login(request):
    if request.method=='POST':
        email = request.POST.get('email')
        password = request.POST.get('password')

        try:
            user = models.Registration.objects.get(email=email)
            if user.password == password:
                request.session['email'] = user.email
                request.session['register_id'] = user.id
                return redirect('dashboard')
            else:
                return HttpResponse("<script> alert('Incorrect Password');window.location.href='/login/';</script>")

        except:
            return HttpResponse("<script> alert('user is not found');window.location.href='/login/';</script>")

    return render(request, 'login.html')

def home(request):
    register_id = request.session.get('register_id')

    if not register_id:
        return redirect('login')

    try:
        user = Registration.objects.get(id=register_id)
    except Registration.DoesNotExist:
        return redirect('login')

    return render(request, 'dashboard.html', {'user': user})

def adminlogin(request):
    if request.method=="POST":
        email=request.POST.get('email')
        password=request.POST.get('password')
        adminemail="admin@gmail.com"
        adminpw="admin2006"
        try:
            if adminemail==email and adminpw==password:
                request.session['email']=adminemail
                return HttpResponse("<script> alert('Login Successfull');window.location.href='/admin_dashboard/';</script>")
            else:
                return HttpResponse("<script> alert('Email or Password Incorrect');window.location.href='/adminlogin/';</script>")
        except:
                return HttpResponse("<script> alert('User is not found');window.location.href='/adminlogin/';</script>")
    return render(request, 'adminlogin.html')

def admin_dashboard(request):

    admin_email = request.session.get('email')

    if not admin_email:
        return redirect('adminlogin')

    total_users = Registration.objects.count()

    total_analyses = SoundAnalysis.objects.count()

    total_detections = 0

    analyses = SoundAnalysis.objects.all()

    for analysis in analyses:

        predictions = analysis.predictions or []

        if isinstance(predictions, list):
            total_detections += len(predictions)

    recent_analyses = SoundAnalysis.objects.select_related(
        'user'
    ).order_by(
        '-uploaded_at'
    )[:8]



    sound_counts = {}

    for analysis in analyses:

        predictions = analysis.predictions or []

        if isinstance(predictions, list):

            for prediction in predictions:

                if isinstance(prediction, dict):

                    sound_name = prediction.get(
                        'sound',
                        'Unknown'
                    )

                    sound_counts[sound_name] = (
                        sound_counts.get(sound_name, 0) + 1
                    )


    sorted_sounds = sorted(
        sound_counts.items(),
        key=lambda item: item[1],
        reverse=True
    )


    top_sounds_data = sorted_sounds[:5]


    top_total = sum(
        count for _, count in top_sounds_data
    )


    top_sounds = []

    for sound_name, count in top_sounds_data:

        if top_total > 0:
            percentage = (
                count / top_total
            ) * 100
        else:
            percentage = 0

        top_sounds.append({
            'name': sound_name,
            'count': count,
            'percentage': round(
                percentage,
                1
            )
        })


    context = {

        'admin_email': admin_email,

        'total_users': total_users,

        'total_analyses': total_analyses,

        'total_detections': total_detections,

        'recent_analyses': recent_analyses,

        'top_sounds': top_sounds,
    }


    return render(
        request,
        'admin_dashboard.html',
        context
    )

def Profile(request):
    if 'email' in request.session:
        email = request.session['email']
        user = models.Registration.objects.get(email=email)
        return render(request,'profile.html',{'user': user})
    return redirect('login')

def editprofile(request):
    if 'email' in request.session:
        email = request.session['email']
        user = models.Registration.objects.get(email=email)
        if request.method == 'POST':
            user.name = request.POST.get('name')
            user.dob = request.POST.get('dob')
            user.email = request.POST.get('email')
            user.gender = request.POST.get('gender')
            user.password = request.POST.get('password')
            user.save()
            request.session['email'] = user.email
            return redirect('profile')
        return render(request,'editprofile.html',{'user':user})
    return redirect('login')


import os
import pandas as pd
import numpy as np
import tensorflow as tf
import tensorflow_hub as hub
import librosa

from django.shortcuts import render, redirect
from django.contrib import messages

from .models import Registration, SoundAnalysis

yamnet_model = hub.load(
    "https://tfhub.dev/google/yamnet/1"
)

class_map_url = (
    "https://raw.githubusercontent.com/tensorflow/models/"
    "master/research/audioset/yamnet/yamnet_class_map.csv"
)

class_map_path = tf.keras.utils.get_file(
    "yamnet_class_map.csv",
    class_map_url
)

class_names = pd.read_csv(class_map_path)


def sound_analysis(request):

    email = request.session.get('email')

    if not email:
        messages.error(
            request,
            "Please login first."
        )

        return redirect('login')


    try:

        user = Registration.objects.get(
            email=email
        )

    except Registration.DoesNotExist:

        messages.error(
            request,
            "User account not found."
        )

        return redirect('login')

    if request.method == 'POST':

        uploaded_file = request.FILES.get(
            'audio_file'
        )

        if not uploaded_file:

            messages.error(
                request,
                "Please select an audio file."
            )

            return redirect('sound_analysis')

        analysis = SoundAnalysis.objects.create(

            user=user,

            audio_file=uploaded_file
        )


        try:

           

            audio_path = analysis.audio_file.path


            waveform, sample_rate = librosa.load(

                audio_path,

                sr=16000,

                mono=True
            )


            duration = len(waveform) / sample_rate

            scores, embeddings, spectrogram = yamnet_model(

                waveform
            )

            mean_scores = tf.reduce_mean(

                scores,

                axis=0
            )

            top_10 = tf.argsort(

                mean_scores,

                direction="DESCENDING"

            )[:10]


            results = []


            for index in top_10:

                index = int(index)


                sound_name = class_names.iloc[index][
                    "display_name"
                ]


                confidence = float(
                    mean_scores[index]
                )


                results.append({

                    "sound": sound_name,

                    "confidence": round(
                        confidence * 100,
                        6
                    )
                })

            analysis.duration = duration

            analysis.sample_rate = sample_rate

            analysis.predictions = results

            analysis.save()

            context = {

                "analysis": analysis,

                "results": results,

                "user": user,

                "audio_url": analysis.audio_file.url

            }


            return render(

                request,

                "sound_analysis.html",

                context
            )


        except Exception as e:

            analysis.delete()

            messages.error(

                request,

                f"Sound analysis failed: {str(e)}"

            )

            return redirect(
                'sound_analysis'
            )

    return render(

        request,

        "sound_analysis.html",

        {
            "user": user
        }

    )

def sound_history(request):

    register_id = request.session.get('register_id')

    if not register_id:
        return redirect('login')

    try:
        user = Registration.objects.get(id=register_id)

    except Registration.DoesNotExist:
        return redirect('login')

    history = SoundAnalysis.objects.filter(
        user=user
    ).order_by('-uploaded_at')

    return render(
        request,
        'soundhistory.html',
        {
            'user': user,
            'history': history
        }
    )

def delete_sound_analysis(request, analysis_id):

    register_id = request.session.get('register_id')

    if not register_id:
        return redirect('login')

    try:
        user = Registration.objects.get(id=register_id)
    except Registration.DoesNotExist:
        return redirect('login')

    analysis = get_object_or_404(
        SoundAnalysis,
        id=analysis_id,
        user=user
    )

    if request.method == "POST":

        if analysis.audio_file:
            analysis.audio_file.delete(save=False)

        analysis.delete()

        messages.success(
            request,
            "Sound analysis deleted successfully."
        )

    return redirect('sound_history')



def userlist(request):
    user=models.Registration.objects.all()
    return render(request,'userlist.html',{'user':user})

def deleteuser(request, id):
    user = models.Registration.objects.get(id=id)
    user.delete()
    return redirect('userlist')

@require_POST
def live_sound_monitor(request):

    email = request.session.get('email')

    if not email:
        return JsonResponse({
            'success': False,
            'message': 'Please login first.'
        }, status=401)

    try:

        user = Registration.objects.get(
            email=email
        )

    except Registration.DoesNotExist:

        return JsonResponse({
            'success': False,
            'message': 'User account not found.'
        }, status=404)

    uploaded_file = request.FILES.get(
        'audio_file'
    )

    if not uploaded_file:

        return JsonResponse({
            'success': False,
            'message': 'No audio received.'
        }, status=400)


    try:

        analysis = SoundAnalysis.objects.create(
            user=user,
            audio_file=uploaded_file
        )


        audio_path = analysis.audio_file.path

        waveform, sample_rate = librosa.load(
            audio_path,
            sr=16000,
            mono=True
        )

        scores, embeddings, spectrogram = yamnet_model(
            waveform
        )


        mean_scores = tf.reduce_mean(
            scores,
            axis=0
        )


        top_index = int(
            tf.argmax(mean_scores)
        )


        sound_name = class_names.iloc[
            top_index
        ]['display_name']


        confidence = float(
            mean_scores[top_index]
        ) * 100

        sound_lower = sound_name.lower()


        high_priority_sounds = [
            'siren',
            'fire alarm',
            'smoke detector',
            'car alarm',
            'emergency vehicle',
            'gunshot',
            'glass',
            'explosion'
        ]


        medium_priority_sounds = [
            'vehicle horn',
            'car horn',
            'doorbell',
            'knock',
            'crying',
            'baby cry'
        ]


        if any(
            keyword in sound_lower
            for keyword in high_priority_sounds
        ):

            priority = 'High'

        elif any(
            keyword in sound_lower
            for keyword in medium_priority_sounds
        ):

            priority = 'Medium'

        else:

            priority = 'Low'

        result = {
            'sound': sound_name,
            'confidence': round(
                confidence,
                2
            ),
            'priority': priority
        }


        analysis.duration = (
            len(waveform) / sample_rate
        )

        analysis.sample_rate = sample_rate

        analysis.predictions = [
            result
        ]

        analysis.save()

        return JsonResponse({

            'success': True,

            'sound': sound_name,

            'confidence': round(
                confidence,
                2
            ),

            'priority': priority

        })


    except Exception as e:

        try:

            if 'analysis' in locals():

                if analysis.audio_file:

                    analysis.audio_file.delete(
                        save=False
                    )

                analysis.delete()

        except Exception:
            pass


        return JsonResponse({

            'success': False,

            'message': str(e)

        }, status=500)





import os
import uuid

from django.conf import settings
from django.http import JsonResponse
from django.shortcuts import render
from django.views.decorators.http import require_POST
from django.core.files import File

from groq import Groq

from .models import SpeechRecord



GROQ_API_KEY = os.getenv("GROQ_API_KEY")

client = Groq(
    api_key=GROQ_API_KEY
)


def speech_page(request):
    if not request.session.get("register_id"):
        return redirect("login")

    return render(request, "speech.html")


@require_POST
def voice_to_text(request):
    register_id = request.session.get("register_id")

    if not register_id:
        return JsonResponse({
            "success": False,
            "message": "Please login first."
        }, status=401)

    try:
        user = Registration.objects.get(id=register_id)
    except Registration.DoesNotExist:
        return JsonResponse({
            "success": False,
            "message": "User account not found."
        }, status=404)

    audio_file = request.FILES.get("audio")

    if not audio_file:
        return JsonResponse({
            "success": False,
            "message": "No audio file received."
        }, status=400)

    filename = f"{uuid.uuid4()}.webm"
    temp_directory = os.path.join(settings.MEDIA_ROOT, "temp_audio")
    os.makedirs(temp_directory, exist_ok=True)
    temp_path = os.path.join(temp_directory, filename)

    try:
        with open(temp_path, "wb+") as destination:
            for chunk in audio_file.chunks():
                destination.write(chunk)

        with open(temp_path, "rb") as audio:
            transcription = client.audio.transcriptions.create(
                file=(filename, audio.read()),
                model="whisper-large-v3-turbo",
                response_format="text"
            )

        converted_text = str(transcription)

        speech_record = SpeechRecord(
            user=user,
            conversion_type="voice_to_text",
            input_text=converted_text
        )

        with open(temp_path, "rb") as audio:
            speech_record.audio_file.save(
                filename,
                File(audio),
                save=False
            )

        speech_record.save()

        return JsonResponse({
            "success": True,
            "text": converted_text,
            "record_id": speech_record.id
        })

    except Exception as e:
        return JsonResponse({
            "success": False,
            "message": str(e)
        }, status=500)

    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)


@require_POST
def text_to_voice(request):
    register_id = request.session.get("register_id")

    if not register_id:
        return JsonResponse({
            "success": False,
            "message": "Please login first."
        }, status=401)

    try:
        user = Registration.objects.get(id=register_id)
    except Registration.DoesNotExist:
        return JsonResponse({
            "success": False,
            "message": "User account not found."
        }, status=404)

    text = request.POST.get("text", "").strip()

    if not text:
        return JsonResponse({
            "success": False,
            "message": "Please enter some text!"
        }, status=400)

    try:
        speech_response = client.audio.speech.create(
            model="canopylabs/orpheus-v1-english",
            voice="troy",
            input=text,
            response_format="wav"
        )

        generated_directory = os.path.join(
            settings.MEDIA_ROOT,
            "generated_voice"
        )
        os.makedirs(generated_directory, exist_ok=True)

        filename = f"{uuid.uuid4()}.wav"
        audio_path = os.path.join(generated_directory, filename)

        speech_response.write_to_file(audio_path)

        speech_record = SpeechRecord(
            user=user,
            conversion_type="text_to_voice",
            input_text=text
        )

        with open(audio_path, "rb") as audio:
            speech_record.output_audio.save(
                filename,
                File(audio),
                save=False
            )

        speech_record.save()

        return JsonResponse({
            "success": True,
            "audio_url": speech_record.output_audio.url,
            "record_id": speech_record.id
        })

    except Exception as e:
        return JsonResponse({
            "success": False,
            "message": str(e)
        }, status=500)

import os
import subprocess
import tempfile

from django.shortcuts import render, get_object_or_404
from django.http import JsonResponse
from django.conf import settings
from django.views.decorators.http import require_POST
from django.core.files import File
from django.utils import timezone

from .models import VoiceRecording
from .audio_classifier import analyze_audio


def voice_record(request):
    if not request.session.get("register_id"):
        return redirect("login")

    return render(
        request,
        "voice_record.html"
    )


@require_POST
def analyze_recorded_voice(request):
    recording = None
    wav_path = None

    register_id = request.session.get("register_id")

    if not register_id:
        return JsonResponse({
            "error": "Please login first."
        }, status=401)

    try:
        user = Registration.objects.get(id=register_id)
    except Registration.DoesNotExist:
        return JsonResponse({
            "error": "User account not found."
        }, status=404)

    try:
        audio = request.FILES.get("audio")

        if not audio:
            return JsonResponse({
                "error": "Please record your voice first."
            }, status=400)

        if audio.size > 20 * 1024 * 1024:
            return JsonResponse({
                "error": "Audio size should be below 20 MB."
            }, status=400)

        # Save the original browser recording with its user.
        recording = VoiceRecording.objects.create(
            user=user,
            audio_file=audio
        )

        original_path = recording.audio_file.path

        # Convert browser WebM/Opus to WAV.
        fd, wav_path = tempfile.mkstemp(suffix=".wav")
        os.close(fd)

        subprocess.run(
            [
                "ffmpeg",
                "-y",
                "-i", original_path,
                "-ac", "1",
                "-ar", "16000",
                "-c:a", "pcm_s16le",
                wav_path
            ],
            check=True,
            capture_output=True
        )

        # Analyze using YAMNet.
        result = analyze_audio(wav_path)

        # Store classification results.
        recording.duration = result["duration"]
        recording.sample_rate = result["sample_rate"]
        recording.detected_sound = result["detected_sound"]
        recording.confidence = result["confidence"]
        recording.classification_results = result["results"]
        recording.save()

        return JsonResponse({
            "success": True,
            "recording_id": recording.id,
            "audio_url": recording.audio_file.url,
            "duration": result["duration"],
            "sample_rate": result["sample_rate"],
            "detected_sound": result["detected_sound"],
            "confidence": result["confidence"],
            "results": result["results"]
        })

    except FileNotFoundError:
        return JsonResponse({
            "error": "FFmpeg is not installed or not available in PATH."
        }, status=500)

    except subprocess.CalledProcessError:
        return JsonResponse({
            "error": "Could not convert the recorded audio."
        }, status=400)

    except Exception as e:
        return JsonResponse({
            "error": str(e)
        }, status=500)

    finally:
        if wav_path and os.path.exists(wav_path):
            os.remove(wav_path)


def voice_result(request, recording_id):

    recording = get_object_or_404(
        VoiceRecording,
        id=recording_id
    )

    return render(
        request,
        'voice_result.html',
        {
            'recording': recording
        }
    )







import os
GROQ_API_KEY = os.getenv("GROQ_API_KEY")

import os
import io

from django.shortcuts import render
from django.conf import settings
from django.core.files.base import ContentFile

from groq import Groq
from gtts import gTTS

from .models import AnnouncementRecord


# =====================================================
# GROQ CLIENT
# =====================================================

client = Groq(api_key=GROQ_API_KEY)


# =====================================================
# ANNOUNCEMENT PROCESSING
# =====================================================

def announcement(request):
    result = None
    error = None

    email = request.session.get("email")

    if not email:
        return redirect("login")

    try:
        user = Registration.objects.get(email=email)
    except Registration.DoesNotExist:
        return redirect("login")

    if request.method == "POST":
        audio_file = request.FILES.get("audio_file")

        if not audio_file:
            error = "Please record or upload an audio file."
            return render(
                request,
                "announcement.html",
                {"error": error}
            )

        try:
            # Save the uploaded recording and associate it with its user.
            record = AnnouncementRecord.objects.create(
                user=user,
                audio_file=audio_file
            )

            # Convert the recording to text.
            saved_audio = record.audio_file

            with saved_audio.open("rb") as audio:
                transcription = client.audio.transcriptions.create(
                    file=(
                        os.path.basename(saved_audio.name),
                        audio.read()
                    ),
                    model="whisper-large-v3-turbo",
                    response_format="json",
                    temperature=0.0
                )

            transcript_text = transcription.text.strip()

            if not transcript_text:
                raise ValueError(
                    "No speech was detected. Please record again."
                )

            record.transcription = transcript_text
            record.save()

            # Extract the important information from the transcription.
            system_prompt = """
            You are an accurate public-announcement and
            speech information extraction assistant.

            Read the transcript and extract ONLY the most
            important actionable facts.

            The recording can be about any topic,
            not only railway announcements.

            Rules:

            - Do not invent, assume, or calculate facts
              that are not stated.

            - Preserve names, numbers, dates, times,
              locations, platform numbers, gate numbers,
              prices, instructions, warnings, and deadlines
              exactly when present.

            - If a field is not mentioned, do not include it.

            - Remove greetings, repetition, filler words,
              and unnecessary explanations.

            - Group related facts into short bullet points.

            - If it is a railway announcement, capture
              train name/number, arrival time, departure
              time, platform number, destination, and delay
              information when stated.

            - If it is another kind of announcement,
              extract the important details relevant to it.

            - Write the final result in clear, concise English.

            - If the transcript is unclear or contains no
              useful information, say so.

            - Output only the final key points,
              with a short heading. No extra commentary.
            """

            completion = client.chat.completions.create(
                model="openai/gpt-oss-20b",
                temperature=0.1,
                messages=[
                    {
                        "role": "system",
                        "content": system_prompt
                    },
                    {
                        "role": "user",
                        "content": (
                            "Extract the key information from "
                            "this transcript:\n\n"
                            + transcript_text
                        )
                    }
                ]
            )

            key_points = completion.choices[0].message.content.strip()

            record.summary = key_points
            record.save()

            # Generate voice audio from the summary.
            tts = gTTS(
                text=key_points,
                lang="en",
                slow=False
            )

            audio_buffer = io.BytesIO()
            tts.write_to_fp(audio_buffer)
            audio_buffer.seek(0)

            record.voice_file.save(
                f"announcement_{record.id}.mp3",
                ContentFile(audio_buffer.read()),
                save=True
            )

            result = record

        except Exception as e:
            error = str(e)

    return render(
        request,
        "announcement.html",
        {
            "result": result,
            "error": error
        }
    )

# =====================================================
# ANNOUNCEMENT HISTORY
# =====================================================

def announcement_history(request):
    email = request.session.get("email")
    if not email:return redirect("login")
    try:
        user = Registration.objects.get(email=email)
    except Registration.DoesNotExist:
        return redirect("login")
    records = AnnouncementRecord.objects.filter(user=user).order_by("-created_at")
    return render(request,"announcements/history.html",{"records": records})


# =====================================================
# VIEW INDIVIDUAL ANNOUNCEMENT
# =====================================================

def announcement_detail(request, record_id):

    record = AnnouncementRecord.objects.get(
        id=record_id
    )

    return render(

        request,

        "announcements/announcement_detail.html",

        {
            "record": record
        }
    )

def admin_sound_list(request):
    sound = (models.SoundAnalysis.objects.select_related("user").order_by("user__email", "-uploaded_at"))
    return render(request, "admin_sound_list.html", {"sound": sound})



def admin_public_annoucement(request):
    announcement = ( models.AnnouncementRecord.objects.select_related("user").order_by("user__email", "-created_at"))
    return render(request,"admin_public_annoucement.html",{"announcement": announcement},)


def admin_delete_announcement(request, announcement_id):
    item = models.AnnouncementRecord.objects.get(id=announcement_id)
    item.delete()
    return redirect("admin_public_annoucement")


def admin_speechrecord(request):
    speechrecord = (SpeechRecord.objects.select_related("user").order_by("user__email", "-created_at"))
    return render(request,"admin_speechrecord.html",{"speechrecord": speechrecord})

def admin_delete_speechrecord(request, speechrecord_id):
    item = models.SpeechRecord.objects.get(id=speechrecord_id)
    item.delete()
    return redirect("admin_speechrecord")


def admin_VoiceRecord(request):
    voicerecord = (VoiceRecording.objects.select_related("user").order_by("user__email", "-created_at"))
    return render(request,"admin_voicerecord.html",{"voicerecordrecord": voicerecord})

def admin_delete_Voicerecord(request, voicerecord_id):
    item = models.VoiceRecording.objects.get(id=voicerecord_id)
    item.delete()
    return redirect("admin_voicerecord")