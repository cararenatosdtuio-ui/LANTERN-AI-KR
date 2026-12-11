LANTERN ANIME STUDIO - PC 로컬 영상 엔진 자동 설치기

1. START_LANTERN_ENGINE.bat을 더블클릭합니다.
2. 설치기가 GPU, VRAM, RAM, 디스크 공간을 확인합니다.
3. NVIDIA GPU 및 25GB 이상 여유 공간이 확인되면 ComfyUI와 Wan 2.2 5B 모델을 설치합니다.
4. 설치 후 ComfyUI 서버가 켜지고 LANTERN ANIME STUDIO가 열립니다.
5. 사이트의 '영상 API 설정' 탭에서 http://127.0.0.1:8188 주소를 테스트합니다.

대용량 모델 다운로드:
- Wan 2.2 5B diffusion model: 약 9.31 GB
- Wan 2.2 VAE: 약 1.31 GB
- UMT5 FP8 text encoder: 약 6.27 GB
합계 약 17GB. 25GB 이상의 디스크 여유를 권장합니다.

주의:
- NVIDIA GPU와 인터넷 연결이 필요합니다.
- 서버는 127.0.0.1 로컬에서만 실행합니다. ComfyUI를 인증 없이 공개 인터넷에 노출하지 마세요.
- ComfyUI 공식 문서상 Wan 2.2 5B는 오프로드를 사용해 8GB VRAM에 맞도록 설계됐지만 실제 속도는 GPU/CPU/RAM에 따라 달라집니다.
- 이 방식은 PC에서 직접 실행하므로 API 생성 크레딧은 들지 않지만 전력, 인터넷 데이터, 디스크 공간을 사용합니다.
- 모델은 Comfy-Org의 공식 Hugging Face 저장소에서 받습니다.
