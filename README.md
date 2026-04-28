# Crossover Filter — FPGA Digital Audio Crossover

A 3-way audio crossover filter implemented in VHDL using cascaded 2nd-order IIR biquad sections. The design splits an input signal into **Low-Pass (LP)**, **Band-Pass (BP)**, and **High-Pass (HP)** frequency bands.

## Overview

This project implements a digital crossover network commonly used in audio systems to route specific frequency ranges to dedicated speakers (woofer, midrange, tweeter). All signal processing is performed in fixed-point arithmetic (Q16.16 format), making the design suitable for real-time FPGA deployment.

## Architecture

The top-level entity `Crossover` instantiates multiple IIR biquad filter stages to form each output band:

```
                  ┌──────────┐   ┌──────────┐
              ┌──►│ IIR LP_1 ├──►│ IIR LP_2 ├──► LP Output
              │   └──────────┘   └──────────┘
              │
              │   ┌──────────┐   ┌──────────┐   ┌──────────┐
 XIN ─────────┼──►│ IIR BP_1 ├──►│ IIR BP_2 ├──►│ IIR BP_3 ├──► BP Output
              │   └──────────┘   └──────────┘   └──────────┘
              │
              │   ┌──────────┐
              └──►│ IIR HP   ├──► HP Output
                  └──────────┘
```

- **Low-Pass**: Two cascaded `IIR_21` stages for a 4th-order Butterworth-type response.
- **Band-Pass**: Two `IIR_21` stages followed by one `IIR_2` stage with high-pass coefficients — effectively a cascaded band-pass section.
- **High-Pass**: A single `IIR_2` stage configured with high-pass coefficients.

## Source Files

| File | Description |
|---|---|
| `Crossover.vhd` | Top-level entity wiring LP, BP, and HP filter chains |
| `IIR_2.vhd` | 2nd-order IIR biquad filter (16-bit gain) |
| `IIR_21.vhd` | 2nd-order IIR biquad filter (32-bit gain, 17-bit internal bus) |
| `IIR_Differentiator.vhd` | IIR biquad configured as a differentiator |
| `IIR_real.vhd` | Floating-point IIR model for behavioral verification |
| `FIR_Filter.vhd` | Transposed-form biquad IIR (early prototype) |
| `doble_iir.vhd` | Two cascaded `IIR_2` instances (standalone test wrapper) |
| `CoefficientsROM.vhd` | ROM storing precomputed filter coefficients |
| `DigitalFilter_tb.vhd` | VHDL testbench for simulation |

## Fixed-Point Format

All arithmetic uses signed **Q16.16** fixed-point representation:

- **16 integer bits** + **16 fractional bits** = 32-bit words.
- Filter coefficients (`a0`, `a1`, `a2`, `b0`, `b1`) and gain are specified as generic parameters, enabling easy reconfiguration for different crossover frequencies.

## Simulation & Verification

The design was **verified exclusively through simulation** using **ModelSim**. No hardware deployment was performed.

### Running the Simulation

1. Open the project in **Aldec Active-HDL** (project file: `P10_Crossover_filter.adf`) or compile the sources manually in ModelSim.
2. Compile all VHDL files located in the `src/` directory.
3. Load the testbench entity `DigitalFilter_tb`.
4. Run the simulation and inspect the waveform viewer to observe the LP, BP, and HP output responses.

The testbench applies a periodic impulse stimulus (`0x0001` for 0.5 µs followed by zeros) at 50 MHz clock frequency, allowing the filter's impulse response to be visualized as a waveform graph.

## Signals

| Port | Direction | Width | Description |
|---|---|---|---|
| `CLK` | Input | 1 bit | System clock |
| `RST` | Input | 1 bit | Active-low reset |
| `STR_LP` | Input | 1 bit | Strobe / enable for LP filter chain |
| `STR_BP` | Input | 1 bit | Strobe / enable for BP filter chain |
| `STR_HP` | Input | 1 bit | Strobe / enable for HP filter chain |
| `XIN` | Input | 16 bits | Input sample (signed integer) |
| `LP` | Output | 16 bits | Low-pass filtered output |
| `BP` | Output | 16 bits | Band-pass filtered output |
| `HP` | Output | 16 bits | High-pass filtered output |

## Tools

- **HDL**: VHDL (IEEE 1993)
- **Simulation**: ModelSim / Aldec Active-HDL
