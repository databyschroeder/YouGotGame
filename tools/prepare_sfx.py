"""Write original sound effects for You Got Game.

These are synthesized here. They are not recordings of other games.
"""

import math
import os
import random
import struct
import wave

RATE = 22050
DST = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")


def clamp(value: float) -> float:
	return max(-1.0, min(1.0, value))


def write_wav(name: str, samples: list[float]) -> None:
	os.makedirs(DST, exist_ok=True)
	path = os.path.join(DST, name)
	with wave.open(path, "w") as wav:
		wav.setnchannels(1)
		wav.setsampwidth(2)
		wav.setframerate(RATE)
		frames = b"".join(struct.pack("<h", int(clamp(sample) * 32767)) for sample in samples)
		wav.writeframes(frames)
	peak = max(abs(sample) for sample in samples) if samples else 0.0
	print(name, "samples", len(samples), "peak", round(peak, 3))


def envelope(i: int, n: int, attack: float, release: float) -> float:
	t = i / RATE
	dur = n / RATE
	rise = 1.0 if attack <= 0.0 else min(1.0, t / attack)
	fall = 1.0
	if t > dur - release:
		fall = max(0.0, (dur - t) / max(release, 0.001))
	return rise * fall


def noise() -> float:
	return random.uniform(-1.0, 1.0)


def shot(duration: float, thump: float, crack: float, body: float) -> list[float]:
	n = int(RATE * duration)
	samples = []
	for i in range(n):
		t = i / RATE
		env = envelope(i, n, 0.002, duration * 0.72)
		burst = noise() * math.exp(-t * crack)
		low = math.sin(2.0 * math.pi * thump * t) * math.exp(-t * body)
		samples.append((burst * 0.72 + low * 0.55) * env)
	return samples


def tone_hit(duration: float, freq: float, grit: float) -> list[float]:
	n = int(RATE * duration)
	samples = []
	for i in range(n):
		t = i / RATE
		env = envelope(i, n, 0.001, duration * 0.8)
		tone = math.sin(2.0 * math.pi * freq * t) * math.exp(-t * 28.0)
		samples.append((tone * 0.7 + noise() * grit * math.exp(-t * 40.0)) * env)
	return samples


def metal(duration: float, freqs: list[float], decay: float) -> list[float]:
	n = int(RATE * duration)
	samples = []
	for i in range(n):
		t = i / RATE
		env = envelope(i, n, 0.002, duration * 0.55)
		tone = 0.0
		for freq in freqs:
			tone += math.sin(2.0 * math.pi * freq * t)
		tone /= max(len(freqs), 1)
		samples.append((tone * 0.62 + noise() * 0.18 * math.exp(-t * 18.0)) * math.exp(-t * decay) * env)
	return samples


def pickup(duration: float, start: float, end: float) -> list[float]:
	n = int(RATE * duration)
	samples = []
	for i in range(n):
		t = i / RATE
		freq = start + (end - start) * (t / duration)
		env = envelope(i, n, 0.01, duration * 0.45)
		samples.append(math.sin(2.0 * math.pi * freq * t) * 0.42 * env)
	return samples


def cave_loop(seconds: float) -> list[float]:
	n = int(RATE * seconds)
	samples = []
	drip_at = [0.7, 1.9, 3.1, 4.4]
	for i in range(n):
		t = i / RATE
		rumble = math.sin(2.0 * math.pi * 46.0 * t) * 0.10
		rumble += math.sin(2.0 * math.pi * 73.0 * t) * 0.05
		air = noise() * 0.035
		drip = 0.0
		for mark in drip_at:
			age = t - mark
			if 0.0 <= age < 0.09:
				drip += math.sin(2.0 * math.pi * 1400.0 * age) * math.exp(-age * 38.0) * 0.22
		samples.append(rumble + air + drip)
	# Crossfade the ends so the loop does not click.
	fade = int(RATE * 0.12)
	for i in range(fade):
		mix = i / fade
		samples[i] = samples[i] * mix + samples[n - fade + i] * (1.0 - mix)
	return samples


def woods_loop(seconds: float) -> list[float]:
	n = int(RATE * seconds)
	samples = []
	chirps = [0.6, 1.8, 3.3, 4.5]
	for i in range(n):
		t = i / RATE
		wind = noise() * 0.028
		wind += math.sin(2.0 * math.pi * 0.35 * t) * 0.02
		leaf = math.sin(2.0 * math.pi * 180.0 * t) * 0.008
		chirp = 0.0
		for mark in chirps:
			age = t - mark
			if 0.0 <= age < 0.12:
				freq = 2100.0 + 400.0 * math.sin(age * 40.0)
				chirp += math.sin(2.0 * math.pi * freq * age) * math.exp(-age * 18.0) * 0.10
		samples.append(wind + leaf + chirp)
	fade = int(RATE * 0.12)
	for i in range(fade):
		mix = i / fade
		samples[i] = samples[i] * mix + samples[n - fade + i] * (1.0 - mix)
	return samples


def city_loop(seconds: float) -> list[float]:
	n = int(RATE * seconds)
	samples = []
	for i in range(n):
		t = i / RATE
		traffic = noise() * 0.04
		traffic += math.sin(2.0 * math.pi * 42.0 * t) * 0.05
		horn = 0.0
		age = t - 2.4
		if 0.0 <= age < 0.28:
			horn = math.sin(2.0 * math.pi * 310.0 * age) * math.exp(-age * 6.0) * 0.08
		samples.append(traffic + horn)
	fade = int(RATE * 0.12)
	for i in range(fade):
		mix = i / fade
		samples[i] = samples[i] * mix + samples[n - fade + i] * (1.0 - mix)
	return samples


def station_loop(seconds: float) -> list[float]:
	n = int(RATE * seconds)
	samples = []
	for i in range(n):
		t = i / RATE
		hum = math.sin(2.0 * math.pi * 58.0 * t) * 0.14
		hum += math.sin(2.0 * math.pi * 116.0 * t) * 0.05
		fan = noise() * 0.03
		samples.append(hum + fan)
	fade = int(RATE * 0.12)
	for i in range(fade):
		mix = i / fade
		samples[i] = samples[i] * mix + samples[n - fade + i] * (1.0 - mix)
	return samples


def main() -> None:
	random.seed(28)
	write_wav("shot_pistol.wav", shot(0.11, 168.0, 38.0, 22.0))
	write_wav("shot_smg.wav", shot(0.07, 210.0, 52.0, 30.0))
	write_wav("shot_scatter.wav", shot(0.18, 92.0, 22.0, 12.0))
	write_wav("shot_enemy.wav", shot(0.09, 190.0, 44.0, 26.0))
	write_wav("hit.wav", tone_hit(0.08, 740.0, 0.35))
	write_wav("hurt.wav", tone_hit(0.14, 220.0, 0.28))
	write_wav("down.wav", tone_hit(0.16, 140.0, 0.22))
	write_wav("door_hit.wav", metal(0.16, [420.0, 860.0, 1290.0], 10.0))
	write_wav("door_open.wav", metal(0.42, [180.0, 310.0, 540.0], 4.5))
	write_wav("rock_hit.wav", metal(0.14, [160.0, 280.0, 510.0], 12.0))
	write_wav("rock_break.wav", metal(0.36, [90.0, 170.0, 260.0], 5.0))
	write_wav("gate_open.wav", metal(0.38, [140.0, 240.0, 390.0], 4.0))
	write_wav("pickup.wav", pickup(0.16, 520.0, 780.0))
	write_wav("medkit.wav", pickup(0.20, 360.0, 540.0))
	write_wav("cave.wav", cave_loop(5.0))
	write_wav("station.wav", station_loop(5.0))
	write_wav("woods.wav", woods_loop(5.0))
	write_wav("city.wav", city_loop(5.0))


if __name__ == "__main__":
	main()
