// The parts of party voice that need no phone: squeezing, unsqueezing, and keeping friends' voices in step.
// 16 kHz, one channel, 40 ms at a time, four bits a sample (IMA ADPCM). Every note stands on its own, so a lost one is only a click.
#pragma once
#include <stdint.h>
#include <string.h>
#include <math.h>

namespace grim {

enum { RATE = 16000, FRAME = 640, HEAD = 14, NOTE = HEAD + FRAME / 2, SEATS = 4, RING = 16000 };

static const int16_t STEP[89] = {7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767};
static const int8_t MOVE[16] = {-1, -1, -1, -1, 2, 4, 6, 8, -1, -1, -1, -1, 2, 4, 6, 8};

struct Adpcm {
	int pred = 0, idx = 0;
	inline int turn(int code) {
		int st = STEP[idx], d = st >> 3;
		if (code & 4) d += st;
		if (code & 2) d += st >> 1;
		if (code & 1) d += st >> 2;
		pred += (code & 8) ? -d : d;
		if (pred > 32767) pred = 32767;
		if (pred < -32768) pred = -32768;
		idx += MOVE[code];
		if (idx < 0) idx = 0;
		if (idx > 88) idx = 88;
		return pred;
	}
	inline int code(int s) {
		int st = STEP[idx], d = s - pred, c = 0;
		if (d < 0) { c = 8; d = -d; }
		if (d >= st) { c |= 4; d -= st; }
		if (d >= st >> 1) { c |= 2; d -= st >> 1; }
		if (d >= st >> 2) c |= 1;
		turn(c);
		return c;
	}
};

// 'G' 'V' 1 255 | who, 4 bytes | order, 2 bytes | first sample, 2 bytes | step, 1 byte | spare | sound
// The game's own notes start with a length under 80000, so their fourth byte is never 255.
static inline bool is_voice(const uint8_t *p, size_t n) { return n >= 4 && p[0] == 'G' && p[1] == 'V' && p[3] == 255; }

static inline void squeeze(const float *in, uint32_t who, uint16_t seq, Adpcm &a, uint8_t *out) {
	out[0] = 'G'; out[1] = 'V'; out[2] = 1; out[3] = 255;
	memcpy(out + 4, &who, 4);
	memcpy(out + 8, &seq, 2);
	int16_t p = (int16_t)a.pred;
	memcpy(out + 10, &p, 2);
	out[12] = (uint8_t)a.idx; out[13] = 0;
	for (int i = 0; i < FRAME; i += 2) {
		int v[2];
		for (int k = 0; k < 2; k++) {
			float f = in[i + k] * 32767.0f;
			v[k] = a.code(f > 32767.0f ? 32767 : f < -32768.0f ? -32768 : (int)lrintf(f));
		}
		out[HEAD + i / 2] = (uint8_t)(v[0] | (v[1] << 4));
	}
}

static inline bool unsqueeze(const uint8_t *in, size_t n, uint32_t *who, uint16_t *seq, float *out) {
	if (n != NOTE || !is_voice(in, n) || in[2] != 1 || in[12] > 88) return false;
	memcpy(who, in + 4, 4);
	memcpy(seq, in + 8, 2);
	int16_t p;
	memcpy(&p, in + 10, 2);
	Adpcm a;
	a.pred = p; a.idx = in[12];
	for (int i = 0; i < FRAME; i += 2) {
		out[i] = a.turn(in[HEAD + i / 2] & 15) / 32768.0f;
		out[i + 1] = a.turn(in[HEAD + i / 2] >> 4) / 32768.0f;
	}
	return true;
}

// two friends at once may add up to more than fits. bend, do not break
static inline int16_t soft(float x) {
	float a = fabsf(x);
	if (a > 0.7f) a = 0.7f + 0.3f * tanhf((a - 0.7f) / 0.3f);
	return (int16_t)lrintf((x < 0.0f ? -a : a) * 32767.0f);
}

// any rate down to 16 kHz: each new sample is the average of the old ones it covers
struct Down {
	double pos = 0.0, acc = 0.0, got = 0.0;
	template <class F> void feed(const float *in, int n, int stride, double rate, F give) {
		double need = rate / (double)RATE;
		for (int i = 0; i < n; i++) {
			double v = in[i * stride], left = 1.0;
			while (got + left >= need) {
				double use = need - got;
				acc += v * use; left -= use;
				give((float)(acc / need));
				acc = 0.0; got = 0.0;
			}
			acc += v * left; got += left;
		}
	}
};

// is anyone talking, or is it the fridge
struct Ear {
	float floor_ = 0.002f;
	int hang = 0;
	bool open(const float *f) {
		float e = 0.0f;
		for (int i = 0; i < FRAME; i++) e += f[i] * f[i];
		e = sqrtf(e / FRAME);
		if (e < floor_) floor_ += (e - floor_) * 0.2f;
		else floor_ += (e - floor_) * (hang > 0 ? 0.0008f : 0.01f); // it learns the room between words, never from the words
		if (floor_ < 0.0006f) floor_ = 0.0006f;
		if (floor_ > 0.012f) floor_ = 0.012f;
		if (e > floor_ * 2.2f && e > 0.0022f) hang = 15; // over half a second of grace, so words keep their ends
		else if (hang > 0) hang--;
		return hang > 0;
	}
};

// one friend's voice, waiting its turn. The caller holds a lock.
struct Seat {
	uint32_t who = 0;
	bool used = false, going = false;
	uint16_t last = 0;
	double heard = -100.0;
	float buf[RING];
	int rd = 0, have = 0;
	void clear() { who = 0; used = going = false; last = 0; heard = -100.0; rd = have = 0; }
	void put(const float *f, uint16_t seq, double now) {
		if (used && now - heard < 2.0) {
			int gap = (int16_t)(seq - last);
			if (gap <= 0) return; // late or twice
			for (int g = 1; g < gap && g < 4; g++) add(nullptr);
		}
		last = seq; heard = now;
		add(f);
	}
	void add(const float *f) {
		if (have + FRAME > RATE / 2) { rd = (rd + FRAME) % RING; have -= FRAME; } // never more than half a second behind
		for (int i = 0; i < FRAME; i++) buf[(rd + have + i) % RING] = f ? f[i] : 0.0f;
		have += FRAME;
	}
	void mix(float *out, int n, double now) {
		if (!going && (have >= FRAME * 3 || (have > 0 && now - heard > 0.16))) going = true; // a little in hand before he starts
		if (!going) return;
		int m = n < have ? n : have;
		for (int i = 0; i < m; i++) out[i] += buf[(rd + i) % RING];
		rd = (rd + m) % RING; have -= m;
		if (have == 0) going = false;
	}
};

} // namespace grim
