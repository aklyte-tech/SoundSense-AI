from django.shortcuts import render
from .import models
from django.shortcuts import render, redirect, HttpResponse
from django.contrib.auth.models import User
from django.contrib.auth.hashers import make_password, check_password
from django.contrib import messages
from .models import Registration, SpeechRecord
from .sound_intelligence import interpret_predictions
from django.shortcuts import render, redirect, get_object_or_404
from django.http import JsonResponse
from django.views.decorators.http import require_POST
from django.conf import settings
from django.views.decorators.csrf import csrf_exempt
from datetime import datetime
import os
import pandas as pd
import tensorflow as tf
import tensorflow_hub as hub
import librosa

from django.views.decorators.csrf import csrf_exempt
from django.http import JsonResponse
from .models import Registration, SoundAnalysis
from .views import yamnet_model, class_names

import pyttsx3
import os
from django.core.files.base import ContentFile


@csrf_exempt
def register1(request):

    if request.method == 'POST':

        name = request.POST.get('name')
        email = request.POST.get('email')
        phone = request.POST.get('phone')
        password = request.POST.get('password')
        confirm = request.POST.get('confirm')
        gender = request.POST.get('gender')
        dob = request.POST.get('dob')

        if not password or not confirm:
            return JsonResponse({
                'message': 'Password fields are empty'
            }, status=400)

        if password != confirm:
            return JsonResponse({
                'message': 'Passwords do not match'
            }, status=400)

        if models.Registration.objects.filter(email=email).exists():
            return JsonResponse({
                'message': 'Email already registered'
            }, status=400)

        try:
            dob = datetime.strptime(dob, '%Y-%m-%d').date() if dob else None
            phone_number = int(phone) if phone else None
        except ValueError:
            return JsonResponse({
                'message': 'Invalid phone number or date of birth'
            }, status=400)

        models.Registration.objects.create(
            name=(name or '').strip(),
            email=(email or '').strip().lower(),
            password=make_password(password),
            confirm_password='',
            phone_number=phone_number,
            dob=dob,
            gender=gender.lower() if gender else None,
        )

        return JsonResponse({
            'message': 'Registration Successful'
        })

    return JsonResponse({
        'message': 'Invalid Request'
    }, status=405)


@csrf_exempt
def login1(request):

    if request.method != 'POST':
        return JsonResponse({
            'status': 'error',
            'message': 'Only POST method allowed'
        }, status=405)

    email = request.POST.get('email')
    password = request.POST.get('password')

    if not email or not password:
        return JsonResponse({
            'status': 'error',
            'message': 'Please enter email and password'
        }, status=400)

    user = models.Registration.objects.filter(
        email=email.strip().lower()
    ).first()

    if not user:
        return JsonResponse({
            'status': 'error',
            'message': 'Email not registered. Please register first.'
        }, status=404)

    # Support existing accounts with legacy plain-text passwords once, then
    # transparently upgrade the stored value to Django's password hash.
    valid_password = check_password(password, user.password or '')
    if not valid_password and user.password == password:
        user.password = make_password(password)
        user.confirm_password = ''
        user.save(update_fields=['password', 'confirm_password'])
        valid_password = True

    if valid_password:
        return JsonResponse({
            'status': 'success',
            'message': 'Login Successful',
            'name': user.name,
            'email': user.email
        })

    return JsonResponse({
        'status': 'error',
        'message': 'Incorrect password'
    }, status=401)


@csrf_exempt
def profile1(request):

    if request.method != 'POST':
        return JsonResponse({
            'status': 'error',
            'message': 'Only POST method allowed'
        }, status=405)

    email = request.POST.get('email')

    if not email:
        return JsonResponse({
            'status': 'error',
            'message': 'Email is required'
        }, status=400)

    user = models.Registration.objects.filter(
        email=email
    ).first()

    if not user:
        return JsonResponse({
            'status': 'error',
            'message': 'User not found'
        }, status=404)

    return JsonResponse({
        'status': 'success',
        'name': user.name,
        'email': user.email,
        'phone_number': user.phone_number,
        'dob': user.dob.strftime('%Y-%m-%d') if user.dob else None,
        'gender': user.gender,
    })


@csrf_exempt
def editprofile1(request):

    if request.method != 'POST':
        return JsonResponse({
            'status': 'error',
            'message': 'Only POST method allowed'
        }, status=405)

    email = request.POST.get('email')
    name = request.POST.get('name')
    phone = request.POST.get('phone')
    dob = request.POST.get('dob')
    gender = request.POST.get('gender')

    if not email:
        return JsonResponse({
            'status': 'error',
            'message': 'Email is required'
        }, status=400)

    user = models.Registration.objects.filter(
        email=email
    ).first()

    if not user:
        return JsonResponse({
            'status': 'error',
            'message': 'User not found'
        }, status=404)

    try:
        if name:
            user.name = name

        if phone:
            user.phone_number = int(phone)

        if dob:
            user.dob = datetime.strptime(
                dob, '%Y-%m-%d'
            ).date()

        if gender:
            user.gender = gender

        user.save()

        return JsonResponse({
            'status': 'success',
            'message': 'Profile updated successfully'
        })

    except ValueError:
        return JsonResponse({
            'status': 'error',
            'message': 'Invalid phone number or date'
        }, status=400)

@csrf_exempt
def sound_analysis_api(request):

    if request.method != 'POST':
        return JsonResponse({
            'success': False,
            'message': 'Only POST method allowed'
        }, status=405)

    email = request.POST.get('email')
    audio_file = request.FILES.get('audio_file')

    if not email or not audio_file:
        return JsonResponse({
            'success': False,
            'message': 'Email and audio file are required'
        }, status=400)

    user = Registration.objects.filter(
        email=email
    ).first()

    if not user:
        return JsonResponse({
            'success': False,
            'message': 'User not found'
        }, status=404)

    allowed_extensions = [
        '.wav', '.mp3', '.ogg', '.flac', '.m4a'
    ]

    extension = os.path.splitext(
        audio_file.name
    )[1].lower()

    if extension not in allowed_extensions:
        return JsonResponse({
            'success': False,
            'message': 'Unsupported audio format'
        }, status=400)

    if audio_file.size > 20 * 1024 * 1024:
        return JsonResponse({
            'success': False,
            'message': 'Audio size should be below 20 MB'
        }, status=400)

    analysis = None

    try:

        analysis = SoundAnalysis.objects.create(
            user=user,
            audio_file=audio_file
        )

        audio_path = analysis.audio_file.path

        waveform, sample_rate = librosa.load(
            audio_path,
            sr=16000,
            mono=True
        )

        if len(waveform) == 0:
            raise ValueError('Audio file is empty')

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
            direction='DESCENDING'
        )[:10]

        results = []

        for index in top_10:

            index = int(index)

            sound_name = class_names.iloc[index][
                'display_name'
            ]

            confidence = float(
                mean_scores[index]
            ) * 100

            results.append({
                'sound': sound_name,
                'confidence': round(confidence, 6)
            })

        analysis.duration = duration
        analysis.sample_rate = sample_rate
        analysis.predictions = results
        analysis.save()

        return JsonResponse({

            'success': True,

            'analysis_id': analysis.id,

            'audio_url': request.build_absolute_uri(
                analysis.audio_file.url
            ),

            'detected_sound': results[0]['sound'],

            'confidence': results[0]['confidence'],

            'duration': round(duration, 2),

            'sample_rate': sample_rate,

            'uploaded_at': analysis.uploaded_at.isoformat(),

            'results': results,
            'intelligence': interpret_predictions(results)

        })

    except Exception as e:

        if analysis:

            if analysis.audio_file:
                analysis.audio_file.delete(save=False)

            analysis.delete()

        return JsonResponse({
            'success': False,
            'message': str(e)
        }, status=500)


@csrf_exempt
def sound_history_api(request):
    if request.method != 'GET':
        return JsonResponse({
            'success': False,
            'message': 'Only GET method allowed'
        }, status=405)

    email = request.GET.get('email', '').strip()

    if not email:
        return JsonResponse({
            'success': False,
            'message': 'Email is required'
        }, status=400)

    user = Registration.objects.filter(email__iexact=email).first()

    if not user:
        return JsonResponse({
            'success': False,
            'message': 'User not found'
        }, status=404)

    analyses = SoundAnalysis.objects.filter(
        user=user
    ).order_by('-uploaded_at')

    history = []

    for analysis in analyses:
        predictions = analysis.predictions or []

        if not isinstance(predictions, list):
            predictions = []

        first_prediction = (
            predictions[0]
            if predictions and isinstance(predictions[0], dict)
            else {}
        )

        audio_file = analysis.audio_file

        history.append({
            'id': analysis.id,
            'audio_name': (
                os.path.basename(audio_file.name)
                if audio_file else 'Audio file unavailable'
            ),
            'audio_url': (
                request.build_absolute_uri(audio_file.url)
                if audio_file else None
            ),
            'detected_sound': first_prediction.get(
                'sound', 'Unknown'
            ),
            'confidence': first_prediction.get('confidence', 0),
            'duration': analysis.duration,
            'sample_rate': analysis.sample_rate,
            'uploaded_at': analysis.uploaded_at.isoformat(),
            'predictions': predictions
        })

    return JsonResponse({
        'success': True,
        'total_analyses': len(history),
        'history': history
    })

from django.core.files.base import ContentFile
from .views import client
 

@csrf_exempt
def voice_to_text_api(request):

    if request.method != 'POST':
        return JsonResponse({
            'success': False,
            'message': 'Only POST method allowed'
        }, status=405)

    email = request.POST.get('email')
    audio = request.FILES.get('audio')

    if not email or not audio:
        return JsonResponse({
            'success': False,
            'message': 'Email and audio are required'
        }, status=400)

    user = Registration.objects.filter(email=email).first()

    if not user:
        return JsonResponse({
            'success': False,
            'message': 'User not found'
        }, status=404)

    record = None

    try:
        record = SpeechRecord.objects.create(
            user=user,
            conversion_type='voice_to_text',
            audio_file=audio
        )

        with record.audio_file.open('rb') as audio_file:
            transcription = client.audio.transcriptions.create(
                file=(
                    os.path.basename(record.audio_file.name),
                    audio_file.read()
                ),
                model='whisper-large-v3-turbo',
                response_format='text'
            )

        record.input_text = str(transcription)
        record.save()

        return JsonResponse({
            'success': True,
            'record_id': record.id,
            'text': record.input_text
        })

    except Exception as e:
        if record:
            record.audio_file.delete(save=False)
            record.delete()

        return JsonResponse({
            'success': False,
            'message': str(e)
        }, status=500)


@csrf_exempt
def text_to_voice_api(request):
    if request.method != 'POST':
        return JsonResponse({
            'success': False,
            'message': 'Only POST method allowed'
        }, status=405)

    email = request.POST.get('email')
    text_input = request.POST.get('text', '').strip()

    if not email or not text_input:
        return JsonResponse({
            'success': False,
            'message': 'Email and text are required'
        }, status=400)

    user = Registration.objects.filter(email=email).first()

    if not user:
        return JsonResponse({
            'success': False,
            'message': 'User not found'
        }, status=404)

    record = None
    temp_file = None

    try:
        record = SpeechRecord.objects.create(
            user=user,
            conversion_type='text_to_voice',
            input_text=text_input
        )

        import tempfile

        with tempfile.NamedTemporaryFile(
            suffix='.wav',
            delete=False
        ) as temp:
            temp_file = temp.name

        engine = pyttsx3.init()
        engine.save_to_file(text_input, temp_file)
        engine.runAndWait()
        engine.stop()

        with open(temp_file, 'rb') as audio:
            record.output_audio.save(
                f'voice_{record.id}.wav',
                ContentFile(audio.read()),
                save=True
            )

        return JsonResponse({
            'success': True,
            'record_id': record.id,
            'audio_url': request.build_absolute_uri(
                record.output_audio.url
            )
        })

    except Exception as e:
        if record:
            if record.output_audio:
                record.output_audio.delete(save=False)
            record.delete()

        return JsonResponse({
            'success': False,
            'message': str(e)
        }, status=500)

    finally:
        if temp_file and os.path.exists(temp_file):
            os.remove(temp_file)

import os
import uuid
import tempfile
import io
import av
import wave

from django.conf import settings
from django.http import JsonResponse
from django.core.files.base import ContentFile
from django.views.decorators.http import require_POST
import shutil
from groq import Groq
from gtts import gTTS
from django.views.decorators.csrf import csrf_exempt
from .models import Registration, AnnouncementRecord


@csrf_exempt
@require_POST
def announcement_api(request):

    email = request.POST.get("email")

    if not email:
        return JsonResponse({
            "success": False,
            "message": "Email is required."
        }, status=400)

    try:
        user = Registration.objects.get(email=email)
    except Registration.DoesNotExist:
        return JsonResponse({
            "success": False,
            "message": "User not found."
        }, status=404)

    audio_file = request.FILES.get("audio_file")

    if not audio_file:
        return JsonResponse({
            "success": False,
            "message": "Please upload or record audio."
        }, status=400)

    if audio_file.size > 100 * 1024 * 1024:
        return JsonResponse({
            "success": False,
            "message": "Audio must be below 100 MB."
        }, status=400)

    record = None
    temp_directory = tempfile.mkdtemp()

    try:
        record = AnnouncementRecord.objects.create(
            user=user,
            audio_file=audio_file,
            transcription="",
            summary=""
        )

        original_path = record.audio_file.path

        # Open audio using PyAV
        container = av.open(original_path)

        audio_stream = next(
            (
                stream for stream in container.streams
                if stream.type == "audio"
            ),
            None
        )

        if audio_stream is None:
            raise ValueError("No audio stream found.")

        # Convert audio to mono, 16 kHz, 16-bit PCM
        resampler = av.AudioResampler(
            format="s16",
            layout="mono",
            rate=16000
        )

        chunk_files = []
        chunk_data = bytearray()

        # Five minutes of audio
        chunk_size = 300 * 16000 * 2

        def save_audio_chunk(data, index):

            chunk_path = os.path.join(
                temp_directory,
                f"chunk_{index:03d}.wav"
            )

            with wave.open(chunk_path, "wb") as wav_file:
                wav_file.setnchannels(1)
                wav_file.setsampwidth(2)
                wav_file.setframerate(16000)
                wav_file.writeframes(data)

            chunk_files.append(chunk_path)

        chunk_index = 0

        # Decode and process audio frames
        for frame in container.decode(audio_stream):

            resampled_frames = resampler.resample(frame)

            for resampled_frame in resampled_frames:

                chunk_data.extend(
                    resampled_frame.to_ndarray().tobytes()
                )

                while len(chunk_data) >= chunk_size:

                    save_audio_chunk(
                        bytes(chunk_data[:chunk_size]),
                        chunk_index
                    )

                    del chunk_data[:chunk_size]
                    chunk_index += 1

        # Flush remaining audio frames
        for resampled_frame in resampler.resample(None):

            chunk_data.extend(
                resampled_frame.to_ndarray().tobytes()
            )

        if chunk_data:
            save_audio_chunk(
                bytes(chunk_data),
                chunk_index
            )

        container.close()

        if not chunk_files:
            raise ValueError("Could not process audio.")

        # Transcribe all audio chunks
        transcript_parts = []

        for chunk_path in chunk_files:

            with open(chunk_path, "rb") as audio:

                transcription = client.audio.transcriptions.create(
                    file=(
                        os.path.basename(chunk_path),
                        audio.read()
                    ),
                    model="whisper-large-v3-turbo",
                    response_format="json",
                    temperature=0.0
                )

            transcript_parts.append(
                transcription.text.strip()
            )

        transcript_text = "\n".join(
            transcript_parts
        ).strip()

        if not transcript_text:
            raise ValueError("No speech detected.")

        record.transcription = transcript_text
        record.save()

        # Extract important information
        completion = client.chat.completions.create(
            model="openai/gpt-oss-20b",
            temperature=0.1,
            messages=[
                {
                    "role": "system",
                    "content": """
                    You are an announcement information extraction
                    assistant.

                    Extract only important information:
                    - Dates and deadlines
                    - Times and locations
                    - Names and numbers
                    - Instructions and warnings
                    - Events and activities

                    Remove greetings and repeated information.
                    Do not invent facts.
                    Use simple English.
                    Present important details as bullet points.
                    """
                },
                {
                    "role": "user",
                    "content": (
                        "Extract important information from:\n\n"
                        + transcript_text
                    )
                }
            ]
        )

        key_points = (
            completion.choices[0].message.content.strip()
        )

        record.summary = key_points
        record.save()

        # Generate voice output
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

        return JsonResponse({
            "success": True,
            "record_id": record.id,
            "full_transcription": record.transcription,
            "important_information": record.summary,
            "summary_audio_url": request.build_absolute_uri(
                record.voice_file.url
            )
        })

    except Exception as e:

        if record:
            record.delete()

        return JsonResponse({
            "success": False,
            "message": str(e)
        }, status=500)

    finally:
        shutil.rmtree(
            temp_directory,
            ignore_errors=True
        )



def api_health(request):
    """Lightweight health endpoint for checking backend connectivity."""
    if request.method != 'GET':
        return JsonResponse({'status': 'error', 'message': 'Only GET method allowed'}, status=405)
    return JsonResponse({
        'status': 'ok',
        'service': 'SoundSense API',
        'message': 'Backend is reachable',
    })


# =========================================================
# PHASE 5: USER ANALYTICS AND PDF REPORTS
# =========================================================

from django.db.models import Count, Sum, Avg
from django.db.models.functions import TruncDate, TruncMonth
from django.utils import timezone
from datetime import timedelta
from django.http import HttpResponse


def sound_analytics_api(request):
    """Return sound-analysis statistics for one registered user."""
    if request.method != 'GET':
        return JsonResponse({'success': False, 'message': 'Only GET method allowed'}, status=405)

    email = (request.GET.get('email') or '').strip().lower()
    if not email:
        return JsonResponse({'success': False, 'message': 'Email is required'}, status=400)

    user = Registration.objects.filter(email=email).first()
    if not user:
        return JsonResponse({'success': False, 'message': 'User not found'}, status=404)

    records = SoundAnalysis.objects.filter(user=user).order_by('-uploaded_at')
    total = records.count()
    aggregates = records.aggregate(total_duration=Sum('duration'), average_duration=Avg('duration'))

    category_counts = {}
    for record in records.only('predictions'):
        predictions = record.predictions or []
        if predictions and isinstance(predictions[0], dict):
            label = str(predictions[0].get('sound') or 'Unknown')
            category_counts[label] = category_counts.get(label, 0) + 1

    top_categories = sorted(
        [{'sound': name, 'count': count} for name, count in category_counts.items()],
        key=lambda item: item['count'], reverse=True
    )[:8]

    monthly_rows = (records.annotate(month=TruncMonth('uploaded_at'))
                    .values('month').annotate(count=Count('id')).order_by('month'))
    monthly = [{'month': row['month'].strftime('%Y-%m'), 'count': row['count']} for row in monthly_rows if row['month']]

    daily_rows = (records.filter(uploaded_at__date__gte=timezone.localdate() - timedelta(days=6))
                  .annotate(day=TruncDate('uploaded_at')).values('day')
                  .annotate(count=Count('id')).order_by('day'))
    daily_map = {row['day'].isoformat(): row['count'] for row in daily_rows if row['day']}
    daily = []
    for offset in range(6, -1, -1):
        day = timezone.localdate() - timedelta(days=offset)
        daily.append({'date': day.isoformat(), 'count': daily_map.get(day.isoformat(), 0)})

    return JsonResponse({
        'success': True,
        'total_analyses': total,
        'total_duration_seconds': round(aggregates['total_duration'] or 0, 2),
        'average_duration_seconds': round(aggregates['average_duration'] or 0, 2),
        'top_categories': top_categories,
        'monthly': monthly,
        'last_7_days': daily,
    })


def sound_analytics_pdf(request):
    """Generate a downloadable PDF summary for a registered user's analyses."""
    if request.method != 'GET':
        return HttpResponse('Only GET method allowed', status=405)
    email = (request.GET.get('email') or '').strip().lower()
    if not email:
        return HttpResponse('Email is required', status=400)
    user = Registration.objects.filter(email=email).first()
    if not user:
        return HttpResponse('User not found', status=404)

    try:
        from reportlab.lib import colors
        from reportlab.lib.pagesizes import A4
        from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
        from reportlab.lib.units import mm
        from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle
    except ImportError:
        return HttpResponse('PDF dependency missing. Install reportlab from requirements.txt.', status=503)

    records = SoundAnalysis.objects.filter(user=user).order_by('-uploaded_at')
    response = HttpResponse(content_type='application/pdf')
    response['Content-Disposition'] = 'attachment; filename="soundsense_report.pdf"'
    doc = SimpleDocTemplate(response, pagesize=A4, rightMargin=18*mm, leftMargin=18*mm, topMargin=18*mm, bottomMargin=18*mm)
    styles = getSampleStyleSheet()
    story = [Paragraph('SoundSense - Sound Analysis Report', styles['Title']),
             Paragraph(f'Account: {user.email}', styles['Normal']),
             Paragraph(f'Generated: {timezone.localtime().strftime("%d %b %Y, %I:%M %p")}', styles['Normal']),
             Spacer(1, 8*mm)]
    story.append(Paragraph(f'Total analyses: {records.count()}', styles['Heading2']))
    data = [['Date', 'Audio file', 'Detected sound', 'Confidence']]
    for record in records[:100]:
        prediction = (record.predictions or [{}])[0]
        sound = str(prediction.get('sound', 'Unknown'))[:42]
        confidence = prediction.get('confidence', 0)
        data.append([timezone.localtime(record.uploaded_at).strftime('%d %b %Y'),
                     str(record.audio_file.name).split('/')[-1][:28], sound, f'{float(confidence):.1f}%'])
    if len(data) == 1:
        data.append(['-', 'No records yet', '-', '-'])
    table = Table(data, repeatRows=1, colWidths=[27*mm, 55*mm, 62*mm, 25*mm])
    table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), colors.HexColor('#172A55')),
        ('TEXTCOLOR', (0,0), (-1,0), colors.white),
        ('FONTNAME', (0,0), (-1,0), 'Helvetica-Bold'),
        ('FONTSIZE', (0,0), (-1,-1), 8),
        ('GRID', (0,0), (-1,-1), .35, colors.HexColor('#D8DEEA')),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, colors.HexColor('#F3F6FC')]),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('LEFTPADDING', (0,0), (-1,-1), 6), ('RIGHTPADDING', (0,0), (-1,-1), 6),
        ('TOPPADDING', (0,0), (-1,-1), 6), ('BOTTOMPADDING', (0,0), (-1,-1), 6),
    ]))
    story.extend([table, Spacer(1, 5*mm), Paragraph('AI classifications are estimates and may be incorrect. This report is informational only.', styles['Italic'])])
    doc.build(story)
    return response
