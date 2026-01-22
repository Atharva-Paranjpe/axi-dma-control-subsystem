# AXI-Lite Multi-Channel DMA Control Subsystem

## Overview

This repository implements a **multi-channel DMA control subsystem** using an **AXI-Lite slave interface**, intended for integration into a larger SoC.

The design focuses on the **control and status plane** of a DMA engine, providing:
- Software-programmable control registers
- Per-channel execution state machines
- Completion status tracking
- Interrupt generation
- Busy / activity indication for power-aware systems

The data-movement path is intentionally abstracted, making this design a clean and extensible **foundation IP** for a full DMA engine.

---

## Block Diagram (Logical)

```
        +-----------------------------+
        |        AXI-Lite Bus          |
        +--------------+--------------+
                       |
               +-------v--------+
               | AXI-Lite Slave |
               | Control Logic  |
               +-------+--------+
                       |
        +--------------+--------------+
        |                             |
+-------v-------+             +-------v-------+
| Channel FSM 0 |             | Channel FSM N |
+-------+-------+             +-------+-------+
        |                             |
        +--------------+--------------+
                       |
              +--------v---------+
              | Status / IRQ     |
              | Aggregation      |
              +------------------+
```

---

## Features

- Parameterizable multi-channel DMA control
- AXI-Lite compliant slave interface
- Independent per-channel FSMs
- Single-cycle completion pulse generation
- Software-visible completion status registers
- Interrupt enable and aggregation logic
- Global and per-channel busy signaling
- Clean reset behavior (no X-propagation)

---

## Register Interface Summary

The AXI-Lite interface exposes registers for:

- Global DMA enable
- Per-channel enable control
- Per-channel completion status
- Interrupt enable masking

Registers are accessed via standard AXI-Lite read/write transactions, supporting full AW/W/B and AR/R handshakes.

---

## Channel Execution Model

Each DMA channel is controlled by an independent finite state machine:

### FSM States
- **IDLE** – Channel inactive
- **RUN** – Channel executing a programmed transfer
- **DONE** – Completion pulse generation

Behavior:
- A single-cycle `ch_done` pulse is generated on completion
- Completion status is latched for software polling
- Channel busy is asserted only during RUN state

---

## Interrupt Behavior

- Each channel has an independent interrupt enable bit
- Completion events are masked by interrupt enables
- Interrupt output is **level-based**, not pulsed
- Interrupt remains asserted until cleared via software

This behavior is suitable for standard SoC interrupt controllers.

---

## File Structure

```
axi_dma_subsystem/
├── rtl/
│   ├── dma_top.sv
│   ├── dma_axi_lite_if.sv
│   └── dma_channel_fsm.sv
│
├── tb/
│   └── tb_dma_top.sv
│
├── docs/
│   └── waveforms/
│       ├── axi_lite_dma_ctrl_write_waveform.png
│       └── dma_busy_and_completion.png
│
├── README.md
└── .gitignore
```

---

## Verification

Verification is performed using a SystemVerilog testbench that:

- Exercises AXI-Lite write transactions
- Programs DMA and channel enables
- Observes FSM execution and completion
- Verifies status latching and interrupt behavior

Representative GTKWave captures are provided under `docs/waveforms/`.

---

## Simulation Instructions

### Compile
```bash
iverilog -g2012 -o sim/dma_sim \
  rtl/dma_top.sv \
  rtl/dma_axi_lite_if.sv \
  rtl/dma_channel_fsm.sv \
  tb/tb_dma_top.sv
```

### Run
```bash
vvp sim/dma_sim
```

### View Waveforms
```bash
gtkwave sim/dma_top.vcd
```

---

## Design Scope and Limitations

This repository intentionally implements **only the DMA control subsystem**.

The following are **out of scope**:
- AXI4 memory-mapped data transfer
- Burst optimization
- Scatter-gather support
- Cache coherency

These features can be layered on top of this control architecture.

---

## Intended Use

- Educational reference for AXI-Lite peripheral design
- Portfolio project demonstrating SoC control-plane RTL
- Foundation for extending into a full DMA engine

---

## License

Provided for educational and portfolio use.
