So here I added whisper.cpp transcription of recording of a discussion we had with my colleague about a library of books.

Files stored here are left.txt and right.txt. It was a stereo recording and I thought it would facilitate telling the
speaker from each other. However, the results are mixed. I am curious whether it would make more sense
to downmix to mono and use "Speaker segmentation via tinydiarize"

I used theese commands for transcription:

ffmpeg -i /home/user/knihovna.wav \
  -map_channel 0.0.0 -ar 16000 -ac 1 -c:a pcm_s16le left.wav \
  -map_channel 0.0.1 -ar 16000 -ac 1 -c:a pcm_s16le right.wav

./build/bin/whisper-cli -m models/ggml-medium.en.bin -f left.wav
./build/bin/whisper-cli -m models/ggml-medium.en.bin -f right.wav

Using ./whisper_README.md, tell me how to re-run the analysis from stereo file /home/user/knihovna.wav
into single transcription file, knihovna.txt

Then, please analyze the transcriptions left.txt and right.txt and tell me, and maybe we can work with this as well.



