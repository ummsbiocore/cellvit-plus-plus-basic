# Overview

**Cellvit Plus Plus Basic** pipeline is designed for automated cell detection and segmentation in histopathological images. It leverages advanced deep learning models to identify and classify cells in whole slide images (WSI) with high precision, supporting various output formats for downstream analysis.

# Key Use cases:

- **Digital Pathology Analysis**: Automated cell detection and counting in histopathological tissue sections.
- **Cell Phenotyping**: Classification of different cell types using pre-trained or custom classifier models.
- **Quantitative Histology**: Generation of cell density maps and spatial analysis metrics for research applications.

# Features

- **Multiple Model Support**: Includes CellViT-SAM-H-x40-AMP.pth, CellViT-Virchow-x40-AMP.pth, and CellViT-256-x40-AMP.pth models for different tissue types and magnifications.
- **Flexible Output Formats**: Supports GeoJSON, graph-based outputs, and binary detection modes with optional compression.
- **GPU Acceleration**: Optimized for GPU processing with automatic mixed precision (AMP) support for faster inference.
- **Scalable Processing**: Configurable batch sizes and resolution settings to handle various image sizes and computational constraints.
- **Custom Classification**: Optional integration of external cell type classifier models for specialized phenotyping tasks.

# Input/Output Specification

## **Inputs**

### Required

### TIFF File

- **Description**: High-resolution TIFF image file containing histopathological tissue section for cell detection analysis.
- **Format**: .tiff
- **Example File Path**: /path/to/input/tissue_slide.tiff

## **Outputs**

### Reported Outputs

These outputs are available in the Report tab after Runs.

- **Output Directory**:
  - Description: Main output directory containing all processed results including cell detection maps, classification results, and metadata
  - Format: Directory structure
  - Example File Path: /output/cellvit_results/
  - Location: Folder

- **Processed TIFF File**:
  - Description: Original TIFF file with overlaid cell detection annotations and segmentation masks
  - Format: .tiff
  - Example File Path: /output/processed_tissue_slide.tiff
  - Location: Folder

### Supporting Outputs

These outputs are generated at intermediate steps and can be useful for debugging or additional analysis.

- **GeoJSON Cell Detections**:
  - Description: Cell detection results in GeoJSON format for visualization in web-based viewers
  - Format: .geojson
  - Example File Path: /output/cell_detections.geojson

- **Cell Graph Data**:
  - Description: Graph representation of cell spatial relationships and connectivity
  - Format: Graph data files
  - Example File Path: /output/cell_graph.json

# **Test Dataset**
One can use the publicly available Openslide image. The link to the file is below:

**[CMU-1-Small-Region.svs](https://openslide.cs.cmu.edu/download/openslide-testdata/Aperio/CMU-1-Small-Region.svs)**

# **References & Additional Documentation**

- **Related Papers**: CellViT: Vision Transformers for Cell Detection and Segmentation in Histopathological Images
- **Container Registry**: quay.io/viascientific/cellvit-plus-plus:1.0.0