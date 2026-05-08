PCM-Based Thermal Energy Storage Heat Exchanger
Numerical Simulation and Thermal Design Calculations
This repository contains the MATLAB and EES codes developed for my Final Year Project on a PCM-based thermal energy storage heat exchanger using Palmitic Acid as the phase change material (PCM).
The project focuses on investigating the transient melting behavior of PCM during thermal charging using hot water flowing through a finned serpentine copper tube heat exchanger. The numerical model was later validated experimentally, and the simulation results showed good agreement with the physical prototype.

Project Objectives

->Study transient PCM melting behavior

->Analyze latent heat thermal energy storage

->Predict PCM temperature evolution and melt fraction

->Evaluate outlet water temperature variation during charging

->Estimate total PCM melting time

->Investigate fin-assisted heat transfer enhancement

->Compare numerical predictions with experimental results


Repository Contents

1. MATLAB Simulation Code
The MATLAB model performs a transient simulation of PCM melting using:

 * Enthalpy method for phase change modeling

 * Thermal resistance network approach

 * Explicit Euler time integration

 * NTU-based heat exchanger analysis

 * Axial segmentation of the serpentine tube


Main Features

 * Dynamic PCM melting simulation


 * Liquid fraction tracking

 * Temperature-dependent thermal behavior

 * Fin efficiency calculations

 * Internal convection and conduction modeling

 * Outlet HTF temperature prediction

 * Energy storage calculations

 * Automated geometry verification

 * Visualization of thermal response and melt progression


Outputs
The simulation generates:

PCM average temperature vs time

PCM liquid fraction vs time

Energy stored vs time

HTF outlet temperature vs time

Axial temperature distribution

Thermal resistance network visualization


2. EES Thermal Design Calculations
The EES code was used for preliminary thermal-hydraulic design and sizing of the heat exchanger.
Calculations Included


Pipe and shell dimensions


Water thermophysical properties


Reynolds and Prandtl numbers


Thermal entrance lengths


Internal convection coefficients


Pipe flow heat transfer analysis


Heat exchanger performance estimation


Required operating conditions


Correlations Used


Internal forced convection correlations


Pipe flow Nusselt number analysis


Exponential heat exchanger temperature relation



Methodology
The PCM melting process is modeled using the enthalpy method, where latent heat effects are incorporated into the effective heat capacity during phase transition. Heat transfer between the HTF and PCM is represented using a thermal resistance network that includes:


Internal convection resistance


Tube wall conduction resistance


PCM conduction resistance


Fin-assisted heat transfer paths


The HTF temperature is updated segment-by-segment along the serpentine tube using NTU analysis, while PCM temperature and liquid fraction are updated transiently using explicit time marching.

PCM Used:
Palmitic Acid



Heat Transfer Fluid:
Water



Software Used:
MATLAB
Engineering Equation Solver (EES)


Applications

Thermal Energy Storage (TES)

 * PCM Heat Exchangers

 * Waste Heat Recovery

 * Latent Heat Storage Systems

 * Thermal Management Systems

 * Heat Transfer Research



Validation
The numerical model was experimentally validated using a fabricated prototype heat exchanger. Simulation predictions for PCM melting time and thermal response showed close agreement with experimental observations.

Author
Syed Muhammad Jasim
Undergraduate Mechanical Engineering Final Year Project
Focused on PCM-based thermal energy storage and heat exchanger analysis.
