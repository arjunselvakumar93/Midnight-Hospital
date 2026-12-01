#!/usr/bin/env python3
"""
Generate voice narration for Midnight Hospital v1.1.0
Uses pyttsx3 for offline text-to-speech conversion to OGG format
"""

import pyttsx3
import os
import sys

def generate_narration():
    """Generate all narration audio files"""

    # Initialize TTS engine
    engine = pyttsx3.init()

    # Set up output directory
    output_dir = "res://assets/audio/narration"
    os.makedirs(output_dir.replace("res://", ""), exist_ok=True)

    # Narration content
    narrations = {
        # Opening Cinematic
        "intro_1": {
            "text": "At midnight, the hospital's emergency signals suddenly went silent.",
            "voice": "narrator",
            "file": "intro_1.ogg"
        },
        "intro_2": {
            "text": "Patients disappeared. Doctors never returned home. The authorities sealed the building.",
            "voice": "narrator",
            "file": "intro_2.ogg"
        },
        "intro_3": {
            "text": "Behind its locked doors, Project Midnight continued.",
            "voice": "narrator",
            "file": "intro_3.ogg"
        },
        "intro_4": {
            "text": "Years later, you wake inside the hospital with no memory of how you arrived.",
            "voice": "narrator",
            "file": "intro_4.ogg"
        },
        "intro_5": {
            "text": "Something is still alive inside these walls.",
            "voice": "narrator",
            "file": "intro_5.ogg"
        },
        "intro_6": {
            "text": "Find out what happened. And whatever you do, don't let it find you.",
            "voice": "narrator",
            "file": "intro_6.ogg"
        },
        # Ghost whispers
        "ghost_whisper_1": {
            "text": "They hurt us...",
            "voice": "ghost",
            "file": "ghost_whisper_1.ogg"
        },
        "ghost_whisper_2": {
            "text": "Why did you come back?",
            "voice": "ghost",
            "file": "ghost_whisper_2.ogg"
        },
        "ghost_whisper_3": {
            "text": "The experiment never ended...",
            "voice": "ghost",
            "file": "ghost_whisper_3.ogg"
        },
    }

    # Configure voices
    voices = engine.getProperty('voices')
    print(f"Available voices: {len(voices)}")
    for i, voice in enumerate(voices):
        print(f"  {i}: {voice.name} ({voice.id})")

    # Set narrator voice (usually first female voice)
    narrator_voice = voices[1].id if len(voices) > 1 else voices[0].id
    ghost_voice = voices[0].id if len(voices) > 0 else voices[0].id

    # Generate each narration
    generated_count = 0
    for key, data in narrations.items():
        file_path = os.path.join(output_dir.replace("res://", ""), data["file"])

        try:
            engine.setProperty('voice', narrator_voice if data["voice"] == "narrator" else ghost_voice)
            engine.setProperty('rate', 150)  # Speech rate
            engine.setProperty('volume', 0.9)

            # Adjust for ghost voice
            if data["voice"] == "ghost":
                engine.setProperty('rate', 120)  # Slower for ghost
                engine.setProperty('volume', 0.7)

            engine.save_to_file(data["text"], file_path)
            engine.runAndWait()

            print(f"Generated: {file_path}")
            generated_count += 1

        except Exception as e:
            print(f"Error generating {key}: {e}")

    print(f"\nGenerated {generated_count} narration files")
    return generated_count > 0

if __name__ == "__main__":
    if generate_narration():
        print("Voice narration generation complete!")
        sys.exit(0)
    else:
        print("Failed to generate narration")
        sys.exit(1)
