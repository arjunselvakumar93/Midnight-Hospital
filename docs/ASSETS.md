# Asset inventory and provenance

Procedural game art and effects audio are original work in this repository. Two legacy narration WAVs were removed from the candidate because their source and redistribution rights have not been established. No external character models, texture packs, paid assets or hosted generation services are required. No project-wide open-source license is granted by this inventory.

| Source | Assets | Delivery and limitations |
| --- | --- | --- |
| `scripts/materials.gd`, `materials/` | Deterministic wall/tile/metal/rust/fabric/glass/skin surfaces and normal/roughness detail | Existing authored materials reused; small generated skin surface, no external texture downloads |
| `scripts/props.gd`, `scenes/hospital.tscn` | Hospital furniture, signs, medical equipment and floor composition | Shared meshes/materials; original modular geometry |
| `scripts/enemy/patient_model.gd` | Patient gown, face, hands, limbs, seams and procedural animation | Lightweight articulated alternative; no licensed character model, motion capture or production skeletal rig |
| `scripts/horror/atmosphere.gd` | Wheelchair, monitor, ceiling panel, decorative closet, room identifiers and transient silhouette | Non-colliding decoration cannot obstruct mandatory routes |
| `scripts/audio/hospital_audio.gd` | Buzz, vent, machinery, drip, hinge/creak, close/knock, monitor/keypad/switch, fuse, alarm, breath, heartbeat, footsteps, healing, inventory/collection, whisper/PA and tension drone | Original seeded 16 kHz PCM synthesized and cached in memory |
| `scripts/horror/director.gd` | Fictional PA/whisper captions and twelve event definitions | Whisper/PA sounds are stylized synthesized textures with captions, not recorded voice acting. Narrative footsteps are identified as a recording and never enter AI hearing |
| `res/assets/audio/narration/` | Narration asset directory | No speech audio is currently shipped. Two legacy WAVs were removed because their generation source and redistribution rights were unverified. Missing clips retain subtitle-only fallback. |
| `docs/screenshots/` | Genuine engine/browser captures | Development views, not promotional paintings or evidence of a human playthrough |

Audio uses the native Godot mixer and stream playback on Web. A pool of twelve transient spatial voices and six room beds bounds overlap. Master, Music, Ambience, Sound effects, Enemy and Dialogue have independent levels. Wall/door ray occlusion is an attenuation approximation, not acoustic propagation. Human sound-level and accessibility review remains required.

Phase 6 adds original knee/elbow/wrist articulation and distance-based gait/footstep cadence, original UI themes/fades and deterministic player/Patient footstep variants. Static instancing reuses the same box meshes/materials within small cells and keeps all collision bodies. No new external asset, recording, model, font, texture pack or runtime dependency was introduced.

Phase 6.1 adds mip levels to the same authored textures; stain albedo keeps its original alpha-test mask. The current browser-menu and browser-gameplay captures were taken from the verified public v0.6.1 build. No new external asset source or license is introduced.

## v1.1 narration provenance review

No narration clips were generated or added. The candidate `en_US-ljspeech-medium` Piper voice card identifies its training dataset as LJ Speech and lists that dataset as public domain; it says the voice was trained from scratch ([voice model card](https://huggingface.co/rhasspy/piper-voices/blob/v1.0.0/en/en_US/ljspeech/medium/MODEL_CARD)). Piper's current licensing guidance says Piper itself grants no license over voice models and does not resolve whether trained models are derivative works; the model trainer/data chain must be assessed separately ([Piper voice licensing](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md)). The reviewed documents did not grant a clear license for generated recordings as distributable game assets. Therefore no Piper model or output is treated as release-cleared. Piper engine code is GPL-3.0-or-later and would remain a generation-time tool only; it is not included in the game. Existing unverified legacy WAVs were removed from the candidate and export. The unmet requirement is authored, intelligible, rights-cleared voice acting; subtitles remain available.
