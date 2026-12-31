from django.urls import path
from django.contrib import admin
from django.urls import path, include
from . import views
from . import views1
urlpatterns=[
    path('api/health/', views1.api_health, name='api_health'),
    path('',views.index,name='index'),
    path('register/',views.register,name='register'),
    path('login/',views.login,name='login'),
    path('dashboard/',views.home,name='dashboard'),
    path('adminlogin/',views.adminlogin,name='adminlogin'),
    path('profile/',views.Profile,name='profile'),
    path('editprofile/',views.editprofile,name='editprofile'),
    path(
        'sound-analysis/',
        views.sound_analysis,
        name='sound_analysis'
    ),

    path(
    'live-monitor/',
    views.live_sound_monitor,
    name='live_sound_monitor'
),

    path(
        'sound-history/',
        views.sound_history,
        name='sound_history'
    ),

    path(
    'sound-history/delete/<int:analysis_id>/',
    views.delete_sound_analysis,
    name='delete_sound_analysis'
),

path(
    'admin_dashboard/',
    views.admin_dashboard,
    name='admin_dashboard'
),

path(
    'userlist/',
    views.userlist,
    name='userlist'
),
path('deleteuser/<int:id>/', views.deleteuser, name='deleteuser'),
path( "speech/", views.speech_page, name="speech_page" ), 
path( "speech/voice-to-text/", views.voice_to_text, name="voice_to_text" ), 
path( "speech/text-to-voice/", views.text_to_voice, name="text_to_voice" ), 
path('voice-record/',views.voice_record,name='voice_record'),
path('analyze-voice/',views.analyze_recorded_voice,name='analyze_voice'),
path('voice-result/<int:recording_id>/',views.voice_result,name='voice_result'),
path('announcement/',views.announcement,name='announcement'),
path('history/',views.announcement_history,name='announcement_history'),
path('history/<int:record_id>/',views.announcement_detail,name='announcement_detail'),
path('admin_sound_list/',views.admin_sound_list,name='admin_sound_list'),
path('admin_public_annoucement/',views.admin_public_annoucement,name='admin_public_annoucement'),
path('admin_delete_announcement/<int:announcement_id>/',views.admin_delete_announcement, name='admin_delete_announcement'),
path('admin_speechrecord/',views.admin_speechrecord,name='admin_speechrecord'),
path('admin_delete_speechrecord/<int:speechrecord_id>/',views.admin_delete_speechrecord, name='admin_delete_speechrecord'),
path('admin_VoiceRecord/',views.admin_VoiceRecord,name='admin_voicerecord'),
path('admin_delete_Voicerecord/<int:voicerecord_id>/',views.admin_delete_Voicerecord, name='admin_delete_Voicerecord'),

path('register1/', views1.register1, name='register1'),
path('login1/', views1.login1, name='login1'),
path('profile1/', views1.profile1, name='profile1'),
path('editprofile1/', views1.editprofile1, name='editprofile1'),
path('sound-analysis-api/', views1.sound_analysis_api, name='sound_analysis_api'),
path('sound-history-api/', views1.sound_history_api, name='sound_history_api'),
path(
    'voice-to-text-api/',
    views1.voice_to_text_api,
    name='voice_to_text_api'
),

path(
    'text-to-voice-api/',
    views1.text_to_voice_api,
    name='text_to_voice_api'
),

path('announcement-api/', views1.announcement_api, name='announcement_api'),



]


# Phase 5: analytics and downloadable report
urlpatterns += [
    path('analytics-api/', views1.sound_analytics_api, name='sound_analytics_api'),
    path('analytics-report.pdf', views1.sound_analytics_pdf, name='sound_analytics_pdf'),
]
