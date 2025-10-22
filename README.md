# Water Quality Monitoring System

A blockchain-based water quality monitoring system built on Stacks using Clarity smart contracts for utilities and environmental agencies tracking water safety parameters and contamination alerts.

## Overview

This system provides real-time water quality monitoring with automated contamination detection and alert mechanisms. It enables utilities and environmental agencies to maintain safe water supplies while ensuring transparency and accountability.

## Real-World Application

Water utilities monitor quality parameters for public safety compliance. This blockchain solution provides:

- **Real-time Monitoring**: Continuous tracking of water quality parameters
- **Contamination Detection**: Automated alerts for unsafe conditions
- **Safety Compliance**: Verification against regulatory standards
- **Transparent Records**: Immutable audit trail of all measurements
- **Alert System**: Immediate notification of quality issues

## Features

### Core Functionality

- **Monitoring Station Management**: Register and track monitoring stations
- **Parameter Recording**: Log pH, turbidity, chlorine, bacteria, and other parameters
- **Threshold Management**: Configure safe ranges for each parameter
- **Alert Generation**: Automatic contamination alerts when thresholds exceeded
- **Historical Tracking**: Complete measurement history per station
- **Status Management**: Track operational, maintenance, and offline stations

### Smart Contract Features

- Owner-based access control for administrative functions
- Automated threshold violation detection
- Real-time alert generation
- Complete measurement audit trail
- Station location and operator tracking
- Timestamp recording for all measurements

## Technical Architecture

### Smart Contracts

- **quality-monitor.clar**: Main contract managing water quality monitoring operations

### Data Structures

- **Monitoring Stations**: Station details, location, and status
- **Quality Measurements**: Parameter readings with timestamps
- **Safety Thresholds**: Acceptable ranges for each parameter
- **Alert Records**: Contamination and violation alerts
- **Measurement History**: Complete audit trail by station

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/oyepejubabatunde405/water-quality-monitoring.git
cd water-quality-monitoring

# Install dependencies
npm install

# Run Clarinet checks
clarinet check
```

### Running Tests

```bash
# Run all tests
npm test

# Check contract syntax
clarinet check

# Open Clarinet console
clarinet console
```

## Usage Examples

### Register a Monitoring Station

```clarity
(contract-call? .quality-monitor register-station
  "Station-A1"              ;; station-code
  "Main Water Treatment"    ;; station-name
  "123 Water St"            ;; location
  'ST2JHG321N6GEFD1XYJ      ;; operator
)
```

### Record Water Quality Measurement

```clarity
(contract-call? .quality-monitor record-measurement
  u1                        ;; station-id
  u72                       ;; ph (7.2 * 10)
  u15                       ;; turbidity
  u25                       ;; chlorine (2.5 * 10)
  u10                       ;; bacteria-count
)
```

### Set Safety Threshold

```clarity
(contract-call? .quality-monitor set-threshold
  "pH"                      ;; parameter-name
  u65                       ;; min-value (6.5 * 10)
  u85                       ;; max-value (8.5 * 10)
)
```

### Query Station Measurements

```clarity
(contract-call? .quality-monitor get-station u1)
```

## Security Considerations

- Only contract owner can register stations and set thresholds
- Authorized operators can record measurements
- All measurements permanently recorded
- Alert generation automatic and immutable
- Threshold changes tracked and auditable

## Compliance

This system supports compliance with:

- EPA Safe Drinking Water Act standards
- State water quality regulations
- Environmental monitoring requirements
- Public health reporting obligations

## Development Roadmap

- [ ] Multi-parameter trend analysis
- [ ] Predictive contamination detection
- [ ] Integration with IoT sensors for automatic data collection
- [ ] Mobile app for field operators
- [ ] Public dashboard for transparency
- [ ] Emergency response protocols

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet check`
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or support:
- Open an issue on GitHub
- Contact the development team
- Review documentation at [Clarity Documentation](https://docs.stacks.co/clarity)

## Acknowledgments

Built with [Clarinet](https://github.com/hirosystems/clarinet) and the Stacks blockchain platform.

---

**Disclaimer**: This is a demonstration project. Production deployment requires integration with certified water quality testing equipment and regulatory approval.
