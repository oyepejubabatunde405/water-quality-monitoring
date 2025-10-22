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
# Water Quality Monitoring System

A blockchain-based water quality monitoring system designed for utilities and environmental agencies to track water safety parameters and manage contamination alerts in real-time.

## Overview

This system provides a transparent, immutable ledger for water quality data, enabling utilities to monitor critical safety parameters and automatically trigger contamination alerts when thresholds are exceeded. Built on the Stacks blockchain using Clarity smart contracts.

## Real-Life Application

Water utilities are required to continuously monitor water quality parameters to ensure public safety. This system digitizes and automates the monitoring process, providing:

- Real-time water quality parameter tracking
- Automated contamination detection and alerts
- Immutable record-keeping for compliance
- Public transparency for water safety data

## Features

### Quality Monitor Contract

The `quality-monitor` contract provides comprehensive water quality monitoring capabilities:

- **Parameter Recording**: Track multiple water quality metrics (pH, turbidity, chlorine levels, bacterial content, etc.)
- **Contamination Detection**: Automatic threshold monitoring with alert generation
- **Historical Data**: Immutable record of all water quality measurements
- **Alert Management**: System for managing and resolving contamination alerts
- **Access Control**: Role-based permissions for authorized personnel only
- **Reporting**: Generate compliance reports and quality summaries

## Smart Contracts

### quality-monitor.clar

Core contract for water quality monitoring with the following capabilities:

- Record water quality measurements from authorized monitoring stations
- Define safety thresholds for various parameters
- Automatically detect and flag contamination events
- Manage alert lifecycle (creation, acknowledgment, resolution)
- Query historical water quality data
- Generate compliance reports

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)

### Installation

```bash
# Clone the repository
git clone https://github.com/[username]/water-quality-monitoring.git

# Navigate to project directory
cd water-quality-monitoring

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

## Usage

### Recording Water Quality Data

Authorized monitoring stations can record water quality measurements:

```clarity
(contract-call? .quality-monitor record-measurement
  u1 ;; station-id
  "pH" ;; parameter-name
  u750 ;; value (7.50 pH)
  block-height ;; timestamp
)
```

### Setting Safety Thresholds

Administrators can define acceptable ranges for water quality parameters:

```clarity
(contract-call? .quality-monitor set-threshold
  "chlorine" ;; parameter-name
  u200 ;; minimum value (2.0 mg/L)
  u400 ;; maximum value (4.0 mg/L)
)
```

### Querying Alerts

Check for active contamination alerts:

```clarity
(contract-call? .quality-monitor get-active-alerts u1) ;; station-id
```

## Architecture

The system uses a decentralized architecture where:

1. **Monitoring Stations**: IoT devices or manual entry points that record water quality data
2. **Smart Contract**: Validates and stores measurements, triggers alerts based on thresholds
3. **Alert System**: Notifies relevant authorities when contamination is detected
4. **Public Interface**: Allows citizens to view water quality data for transparency

## Security

- Only authorized monitoring stations can record measurements
- Role-based access control for administrative functions
- Immutable audit trail of all quality measurements
- Threshold modifications require multi-signature approval

## Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/quality-monitor_test.ts
```

## Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes (`git commit -am 'Add new feature'`)
4. Push to the branch (`git push origin feature/improvement`)
5. Create a Pull Request

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- Open an issue on GitHub
- Contact: [support email]

## Acknowledgments

Built for water utilities and environmental agencies committed to ensuring safe drinking water through transparent, automated monitoring systems.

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
