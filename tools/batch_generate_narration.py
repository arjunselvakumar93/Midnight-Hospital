#!/usr/bin/env python3
"""
Batch generate all narration for Midnight Hospital v1.1.0
Using pyttsx3 for offline text-to-speech
"""

import pyttsx3
import os
import sys

def setup_engine():
    """Initialize TTS engine with optimal settings"""
    engine = pyttsx3.init()
    return engine

def generate_narration_batch():
    """Generate all narration audio files"""

    engine = setup_engine()
    output_dir = "res/assets/audio/narration"
    os.makedirs(output_dir, exist_ok=True)

    # All narration content
    narrations = {
        # Chapter 1 - Opening cinematic (6 lines)
        "intro_1": {"text": "At midnight, the hospital's emergency signals suddenly went silent.", "rate": 150},
        "intro_2": {"text": "Patients disappeared. Doctors never returned home. The authorities sealed the building.", "rate": 150},
        "intro_3": {"text": "Behind its locked doors, Project Midnight continued.", "rate": 150},
        "intro_4": {"text": "Years later, you wake inside the hospital with no memory of how you arrived.", "rate": 150},
        "intro_5": {"text": "Something is still alive inside these walls.", "rate": 150},
        "intro_6": {"text": "Find out what happened. And whatever you do, don't let it find you.", "rate": 150},

        # Chapter 2 intro
        "ch2_intro": {"text": "The surgical department reveals unsettling evidence. Something continues behind these sealed doors.", "rate": 150},

        # Chapter 3 intro
        "ch3_intro": {"text": "Underground, in the morgue, you discover the scope of what happened here.", "rate": 150},

        # Chapter 4 intro
        "ch4_intro": {"text": "Project Midnight's true purpose becomes clear. And you may be the subject.", "rate": 150},

        # Chapter 5 intro
        "ch5_intro": {"text": "The final path leads toward truth. What will you choose?", "rate": 150},

        # Ghost whispers (slower, quieter)
        "ghost_1": {"text": "They hurt us...", "rate": 120},
        "ghost_2": {"text": "Why did you come back?", "rate": 120},
        "ghost_3": {"text": "The experiment never ended.", "rate": 120},
        "ghost_4": {"text": "Help me... please...", "rate": 120},
        "ghost_5": {"text": "Don't let it see you.", "rate": 120},
    }

    generated = 0
    failed = 0

    for clip_id, data in narrations.items():
        file_path = os.path.join(output_dir, f"{clip_id}.wav")

        try:
            engine.setProperty('rate', data.get('rate', 150))
            engine.setProperty('volume', 0.9)

            engine.save_to_file(data['text'], file_path)
            engine.runAndWait()

            if os.path.exists(file_path):
                size = os.path.getsize(file_path)
                print(f"Generated {clip_id}.wav ({size} bytes)")
                generated += 1
            else:
                print(f"Failed to save {clip_id}")
                failed += 1

        except Exception as e:
            print(f"Error generating {clip_id}: {str(e)[:60]}")
            failed += 1

    print(f"\nComplete: {generated} files generated, {failed} failed")
    return generated > 0

if __name__ == "__main__":
    if generate_narration_batch():
        print("Voice narration generation successful!")
        sys.exit(0)
    else:
        print("Voice narration generation had failures")
        sys.exit(1)
