# Aquaculture Monitoring System

A comprehensive blockchain-based system for sustainable seafood production monitoring using Clarity smart contracts.

## Overview

This system provides end-to-end traceability and monitoring for aquaculture operations, covering five critical areas:

1. **Fish Health Monitoring** - Disease prevention and health tracking
2. **Feed Quality Management** - Nutrition tracking and feed optimization
3. **Water Quality Assessment** - Environmental impact monitoring
4. **Harvest Tracking** - Processing verification and traceability
5. **Sustainability Certification** - Consumer transparency and compliance

## Smart Contracts

### 1. Fish Health Monitor (`fish-health.clar`)
- Records fish health assessments and disease incidents
- Tracks mortality rates and health interventions
- Manages vaccination and treatment records

### 2. Feed Quality Tracker (`feed-quality.clar`)
- Monitors feed composition and nutritional values
- Tracks feed batch origins and quality certifications
- Records feeding schedules and consumption rates

### 3. Water Quality Monitor (`water-quality.clar`)
- Measures water parameters (temperature, pH, oxygen, salinity)
- Tracks environmental compliance metrics
- Records water treatment and filtration data

### 4. Harvest Tracker (`harvest-tracker.clar`)
- Documents harvest events and processing steps
- Maintains chain of custody records
- Tracks product distribution and retail endpoints

### 5. Sustainability Certifier (`sustainability.clar`)
- Issues and manages sustainability certifications
- Aggregates compliance data across all monitoring systems
- Provides consumer-facing transparency reports

## Key Features

- **Immutable Records**: All monitoring data stored on blockchain
- **Real-time Tracking**: Continuous monitoring of critical parameters
- **Compliance Automation**: Automated sustainability scoring
- **Consumer Transparency**: Public access to certification data
- **Traceability**: Complete farm-to-table tracking

## Data Types

- **Farm Operations**: Unique farm identification and operator management
- **Batch Tracking**: Individual fish batch lifecycle monitoring
- **Quality Metrics**: Standardized measurement and scoring systems
- **Certification Status**: Multi-level sustainability ratings
- **Audit Trails**: Complete historical record keeping

## Getting Started

1. Deploy contracts to Stacks blockchain
2. Initialize farm operations and operator permissions
3. Begin monitoring data collection
4. Generate sustainability certifications
5. Provide consumer access to transparency data

## Testing

Run the complete test suite with:
\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and integration scenarios using Vitest framework.
