# LANTERN ANIME STUDIO

Korean-language anime production workspace for the project “최약체로 환생했는데 사실은 신급 존재였습니다”.

## Features
- Season 1 episode workspace (12 episodes)
- Korean scene direction and Japanese dialogue fields
- ComfyUI local HTTP API integration: submit API-format workflows to POST /prompt and poll /history/{prompt_id}
- Import generated videos into scenes
- Browser MP4 assembly with ffmpeg.wasm
- Browser-local project persistence and JSON backup

## Video generation requirements
This is a free static web app; it does not include cloud GPU compute. For no-credit generation, run ComfyUI and a compatible video model such as Wan on your own PC, import an API-format workflow JSON, and connect the local ComfyUI server. Generation speed depends on local GPU memory and hardware.

The ComfyUI server must allow requests from the app origin via CORS. Do not expose an unauthenticated ComfyUI server to the public internet.

ZSky web free generation is not the same as its developer API. ZSky documents developer API access as included with the Max plan; this app does not pretend the free web account is a free external API.

Project state is stored in the browser. Use the Project Backup button regularly.