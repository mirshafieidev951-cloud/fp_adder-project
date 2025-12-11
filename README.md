# 32-bit Floating Point Adder (IEEE 754 Standard) 🧮

This repository contains a Verilog implementation of a **Single-Precision Floating-Point Adder** compliant with the **IEEE 754** standard. The design features a fully combinational architecture capable of handling addition and subtraction of floating-point numbers with high precision.

## 🚀 Key Features
* **Standard Compliance:** Supports IEEE 754 Single Precision (32-bit) format.
* **Rounding Scheme:** Implements **Round to Nearest, Ties to Even** logic for maximum accuracy.
* **Architecture:**
  * **Barrel Shifter:** For efficient mantissa alignment and normalization.
  * **Leading One Detector (LOD):** Combinational logic for rapid post-addition normalization.
  * **Overflow Handling:** Detects and handles overflow during rounding and normalization stages.
* **Verification:** Validated against **50+ Million random test vectors** with zero errors.

## ⚙️ Design Stages
The adder pipeline consists of the following stages:
1.  **Unpacking:** Separating Sign, Exponent, and Mantissa (including the hidden bit).
2.  **Alignment:** Comparing exponents and shifting the smaller number's mantissa to the right using the difference.
3.  **Addition/Subtraction:** Performing Two's Complement addition based on the sign bits.
4.  **Normalization:** Converting the result back to scientific notation using a priority encoder (LOD).
5.  **Rounding:** Adjusting the result based on Guard, Round, and Sticky bits.
6.  **Packing:** Assembling the final 32-bit result.

## 📄 Documentation
For a detailed explanation of the datapath, implementation challenges, and simulation logs, please refer to the project report:
👉 **[Download Project Report (PDF)](fpadder.pdf)**

## 🧪 Simulation & Testing
The design was simulated using **ModelSim**. The testbench applies random vectors to cover corner cases (such as renormalization and rounding overflows).
