# Neural System Identification of a Cart-Pole System

This repository contains the MATLAB implementation of a **Learning-based System Identification** for a Cart-Pole inverted pendulum. The project was developed as part of a university course on Neural Networks.

The primary goal of this project is to develop a high-fidelity, computationally efficient neural surrogate model capable of predicting the non-linear dynamics of the Cart-Pole. This model is specifically designed to act as the internal prediction engine for a **Non-Linear Model Predictive Control (NMPC)** framework.

## Project Overview

Traditional control strategies rely on complex analytical differential equations. In this project, a **Black-Box** data-driven approach is utilized. By leveraging a Multilayer Perceptron (MLP) within a **NARX** (Nonlinear Autoregressive Exogenous) architecture, the network learns the state transition function directly from simulated experimental data.

### Key Features
* **Residual Learning:** The network is trained to predict the *state increment* ($\Delta x$) rather than the absolute future state, ensuring numerical stability and faster convergence.
* **Feature Engineering for Physical Invariance:**
  * **Translational Invariance:** The absolute cart position ($p$) is removed from the input features to prevent the network from learning spurious spatial correlations.
  * **Trigonometric Projection:** The unbounded angle ($\theta$) is projected into $\sin(\theta)$ and $\cos(\theta)$ to solve the angular wraparound problem and provide continuous, bounded features.
* **Optimization:** Trained using the Levenberg-Marquardt algorithm with Early Stopping to prevent overfitting to the numerical noise of the ODE solver.

##  Results and Validation

The model's robustness was validated using a strict **Closed-Loop (Free-Run) Simulation**. 
Instead of relying on ground-truth data at each step (One-Step-Ahead), the network uses its own past predictions recursively to forecast future states.

The neural surrogate demonstrates exceptional short-to-medium-term accuracy, matching the physical ground truth (ODE45 integration) perfectly for over 100 steps (5 seconds). Since standard MPC prediction horizons typically range from 10 to 30 steps, this model guarantees highly reliable dynamic constraints for real-time optimal control.

