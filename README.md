# Sustainable Collaborative Strategy in Pharmaceutical Logistics

[![MATLAB](https://img.shields.io/badge/Code-MATLAB-orange)](https://www.mathworks.com/products/matlab.html)
[![Paper](https://img.shields.io/badge/Paper-IJPR-red)](https://doi.org/10.1080/00207543.2023.2289659)

Official MATLAB implementation for the paper: **"Sustainable Collaborative Strategy in Pharmaceutical Refrigerated Logistics Routing Problem"** (*IJPR*, 2023).

## 📂 Code Structure

### 1. Main Scripts (Strategies)
Run these scripts to execute the three collaborative strategies proposed in the paper:

* **`main_SAVNSmodel1.m`** $\rightarrow$ **CC Strategy** (Clustering VRP Cooperation).
* **`main_SAVNSmodel2.m`** $\rightarrow$ **BOC Strategy** (Balanced OVRP Cooperation).
* **`main_SAVNSmodel3.m`** $\rightarrow$ **RBOC Strategy** (Re-balancing OVRP Cooperation).

### 2. Auxiliary Functions
Helper modules for the **SAVNS** algorithm and constraints handling:

* **Initialization:** `GenerateInitialSolutionPFIH.m`, `GenerateInitialSolutionRAND.m`, `InsertClient.m`
* **Heuristic Operators:** `LocalResearch.m` (VNS Core), `cross_exchange.m`, `changePost.m`
* **Evaluation & Constraints:** `cal_ob.m` (Objective Function), `check.m`, `IsSolution.m`, `dist.m`
* **Specific Modules:** `ImbalanceElimination.m` (Flow Balance), `Postbalance.m` (For RBOC re-balancing)
* **Visualization:** `draw.m` (Plotting routes)

## 🚀 How to Run
1.  Ensure **MATLAB** is installed.
2.  Run the target strategy directly:
    ```matlab
    >> main_SAVNSmodel3  % Example: Running RBOC strategy
    ```

## 📝 Citation
```bibtex
@article{chen2023sustainable,
  title={Sustainable collaborative strategy in pharmaceutical refrigerated logistics routing problem},
  author={Chen, Tingting and Chu, Feng and Zhang, Jiantong and Sun, Jiaqing},
  journal={International Journal of Production Research},
  volume={61},
  number={24},
  pages={8453--8475},
  year={2023},
  publisher={Taylor \& Francis}
}
