



from django.shortcuts import render, redirect
from . models import DetectedSafety
from . forms import UserPersonalForm, UserRegisterForm
from django.contrib.auth import authenticate, login,logout
from django.contrib import messages
import numpy as np
import joblib


def Landing_1(request):
    return render(request, '1_Landing.html')

def Register_2(request):
    form = UserRegisterForm()
    if request.method =='POST':
        form = UserRegisterForm(request.POST)
        if form.is_valid():
            form.save()
            user = form.cleaned_data.get('username')
            messages.success(request, 'Account was successfully created. ' + user)
            return redirect('Login_3')

    context = {'form':form}
    return render(request, '2_Register.html', context)


def Login_3(request):
    if request.method =='POST':
        username = request.POST.get('username')
        password = request.POST.get('password')

        user = authenticate(username=username, password=password)

        if user is not None:
            login(request, user)
            return redirect('Home_4')
        else:
            messages.info(request, 'Username OR Password incorrect')

    context = {}
    return render(request,'3_Login.html', context)

def Home_4(request):
    return render(request, '4_Home.html')

def Teamates_5(request):
    return render(request,'5_Teamates.html')

def Domain_Result_6(request):
    return render(request,'6_Domain_Result.html')

def Problem_Statement_7(request):
    return render(request,'7_Problem_Statement.html')
    

def Per_Info_8(request):
    if request.method == 'POST':
        fieldss = ['firstname','lastname','age','address','phone','city','state','country']
        form = UserPersonalForm(request.POST)
        if form.is_valid():
            print('Saving data in Form')
            form.save()
        return render(request, '4_Home.html', {'form':form})
    else:
        print('Else working')
        form = UserPersonalForm(request.POST)    
        return render(request, '8_Per_Info.html', {'form':form})
    

import firebase_admin
from firebase_admin import credentials,db 

def initialize_firebase():
    if not firebase_admin._apps:
        cred = credentials.Certificate("C:/Users/JAISURYA/Downloads/python-java/python-java/ITPCV01-FINAL CODING/DEPLOYMENT/PROJECT/APP/constructionsafety-d94d6-firebase-adminsdk-fbsvc-04bdc25278.json")
        firebase_admin.initialize_app(cred, {
            'databaseURL': 'https://constructionsafety-d94d6-default-rtdb.firebaseio.com/'  
        })

initialize_firebase()
ref = db.reference('license_plates')
    
    
import cv2
import numpy as np
import os
import pyttsx3
from datetime import datetime
import csv
from django.shortcuts import render
import face_recognition
import serial
import cvzone
import math
import pygame

from ultralytics import YOLO
from APP.models import DetectedSafety
from django.utils import timezone

def Deploy_9(request):
    if request.method == 'POST':

        # Load face recognition data
        path = 'APP/data'
        stdImg = []
        stdName = []
        myList = os.listdir(path)
        for cl in myList:
            curimg = cv2.imread(f'{path}/{cl}')
            stdImg.append(curimg)
            stdName.append(os.path.splitext(cl)[0])
        studentName = [name.upper() for name in stdName]
        print('Employee Names in the List is :', studentName)

        # Define counters for face detection
        s1 = s2 = s3 = 0
        
        
        stdname_copy = studentName.copy()

        # Define function for resizing images
        def resize(img, size):
            width = int(img.shape[1] * size)
            height = int(img.shape[0] * size)
            dimension = (width, height)
            return cv2.resize(img, dimension, interpolation=cv2.INTER_AREA)

        # Define function for finding face encodings
        def findEncoding(images):
            imgEncodings = []
            for img in images:
                img = resize(img, 0.50)
                img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
                encodeimg = face_recognition.face_encodings(img)[0]
                imgEncodings.append(encodeimg)
            return imgEncodings

        # Get face encodings
        EncodeList = findEncoding(stdImg)

        # Initialize video capture
        cap = cv2.VideoCapture(0)

        # Load YOLO model for safety detection
        model = YOLO('APP/best.pt')

        # Initialize pygame mixer
        pygame.mixer.init()

        # Safety class names
        classnames = ['Hardhat', 'Mask', 'NO-Hardhat', 'NO-Mask', 'NO-Safety Vest', 'Person', 'Safety Cone', 'Safety Vest', 'machinery', 'vehicle']

        # Define function to play audio
        def play_audio(audio_file):
            pygame.mixer.music.load(audio_file)
            pygame.mixer.music.play()

        # Initialize CSV file for attendance
  

        # Initialize frame counter
        frame_number = 0
        
        

        # Main loop for processing video frames
        while True:
            
            success, frame = cap.read()
            frame = cv2.resize(frame, (640, 480))
            Smaller_frames = cv2.resize(frame, (0, 0), None, 0.25, 0.25)

            # Face detection
            facesInFrame = face_recognition.face_locations(Smaller_frames)
            encodeFacesInFrame = face_recognition.face_encodings(Smaller_frames, facesInFrame)
            
            for encodeFace, faceloc in zip(encodeFacesInFrame, facesInFrame):
                matches = face_recognition.compare_faces(EncodeList, encodeFace)
                facedis = face_recognition.face_distance(EncodeList, encodeFace)

                # Check if a match is found
                if any(matches):
                    matchIndex = np.argmin(facedis)
                    if facedis[matchIndex] < 0.65:  # 0.6 is a common threshold for face matching
                        name = studentName[matchIndex].upper()
                        y1, x2, y2, x1 = faceloc
                        y1, x2, y2, x1 = y1 * 4, x2 * 4, y2 * 4, x1 * 4
                        cv2.rectangle(frame, (x1, y1), (x2, y2), (0, 255, 0), 3)
                        cv2.rectangle(frame, (x1, y2 - 25), (x2, y2), (0, 255, 0), cv2.FILLED)
                        cv2.putText(frame, name, (x1 + 6, y2 - 6), cv2.FONT_HERSHEY_COMPLEX, 1, (255, 255, 255), 2)
                        print(f"Detected: {name}")

                        if name in ['BALAJI', 'JAISURYA']:
                            print(f'{name} is detected')
                            initialize_firebase()
                            ref = db.reference('Boat')
                            data_to_store = {
                                    'direction':name,
                                }
                            ref.set(data_to_store)
                            
                            
                            # Object detection follows after face is detected
                            result = model(frame, stream=True)
                            for info in result:
                                boxes = info.boxes
                                for box in boxes:
                                    confidence = math.ceil(box.conf[0] * 100)
                                    Class = int(box.cls[0])
                                    if confidence > 50:
                                        x1, y1, x2, y2 = map(int, box.xyxy[0])
                                        cv2.rectangle(frame, (x1, y1), (x2, y2), (255, 0, 0), 2)
                                        cv2.putText(frame, f'{classnames[Class]} {confidence}%', (x1, y1 - 10), cv2.FONT_HERSHEY_COMPLEX, 0.6, (0, 255, 0), 1)

                                        # Separate if-else blocks for each class
                                        if classnames[Class] in ['NO-Hardhat']:
                                            play_audio('APP/alarm.mp3')
                                            print(f'{classnames[Class]} detected')
                                            initialize_firebase()
                                            ref = db.reference('NO-Mask')
                                            data_to_store = {
                                                    'direction':'NO-Hardhat',
                                                }
                                            ref.set(data_to_store)
                                            DetectedSafety.objects.create(
                                            frame_number=frame_number,
                                            class_name=classnames[Class],
                                            confidence=100,  # As face matching is done
                                            coordinates=f"{x1}, {y1}, {x2}, {y2}",
                                            name=name,
                                            timestamp=timezone.now()
                                        )
                                        

                                        elif classnames[Class] in ['Hardhat']:
                                            print(f'{classnames[Class]} detected')
                                            initialize_firebase()
                                            ref = db.reference('NO-Mask')
                                            data_to_store = {
                                                    'direction':'Hardhat',
                                                }
                                            ref.set(data_to_store)
                                            DetectedSafety.objects.create(
                                            frame_number=frame_number,
                                            class_name=classnames[Class],
                                            confidence=100,  # As face matching is done
                                            coordinates=f"{x1}, {y1}, {x2}, {y2}",
                                            name=name,
                                            timestamp=timezone.now()
                                        )
                                    
                                    frame_number += 1
                                    
                else:
                    # Handle faces that don't match any known encodings
                    y1, x2, y2, x1 = faceloc
                    y1, x2, y2, x1 = y1 * 4, x2 * 4, y2 * 4, x1 * 4
                    cv2.rectangle(frame, (x1, y1), (x2, y2), (0, 0, 255), 3)
                    cv2.putText(frame, 'INTRUDER ALERT', (x1 + 6, y2 - 6), cv2.FONT_HERSHEY_COMPLEX, 1, (255, 255, 255), 2)
                    play_audio('APP/alarm.mp3')
                    print('Intruder detected')
            

            # Display the frame
            cv2.imshow('Frame', frame)

            # Break loop on 'q' key press
            if cv2.waitKey(1) & 0xFF == ord('q'):
                break
        saved_Safety = DetectedSafety.objects.all()
        # Cleanup
        cap.release()
        cv2.destroyAllWindows()
        

        return render(request, '9_Deploy.html', {"PREDICTION": cv2.imshow('frame', frame), "saved_Safety": saved_Safety})
    
    else:
        return render(request, '9_Deploy.html')

        
def Per_Database_10(request):
    models = DetectedSafety.objects.all()
    return render(request, '10_Per_Database.html', {'models':models})

def Logout(request):
    logout(request)
    return redirect('Login_3')





