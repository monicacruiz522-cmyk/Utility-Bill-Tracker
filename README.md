# Utility Bill Tracker

A comprehensive blockchain-based utility bill tracking application built on Stacks using Clarity smart contracts. This application helps users track monthly utility bills and identify usage patterns to optimize costs and consumption.

## Overview

The Utility Bill Tracker is designed to help individuals and households monitor their monthly utility expenses across different services including electricity, water, gas, and internet. By leveraging blockchain technology, the system provides transparent, immutable records of utility consumption and costs, enabling better financial planning and energy efficiency analysis.

## Key Features

### 💡 Bill Recording & Management
- Record monthly electricity, water, gas, and internet bills
- Store detailed consumption data and cost information
- Track multiple utility providers and service types
- Historical bill data with timestamp tracking
- Secure, tamper-proof records on the blockchain

### 📊 Usage Analysis & Insights
- Compare monthly usage across different time periods
- Identify seasonal consumption patterns
- Calculate average monthly costs per utility type
- Track cost trends and price changes over time
- Generate savings recommendations based on usage patterns

### 📈 Cost Optimization
- Detect unusual spikes in consumption or costs
- Set budget alerts and thresholds
- Compare costs across different utility providers
- Track savings from energy efficiency improvements
- Monitor return on investment for energy-saving measures

## Smart Contracts

### 1. Bill Logger Contract
The `bill-logger` contract handles all bill recording and management operations:
- Recording monthly utility bills with detailed metadata
- Managing different utility types (electricity, water, gas, internet)
- Storing consumption data, costs, and billing periods
- Tracking utility providers and service plans
- Maintaining user-specific bill histories

### 2. Usage Analyzer Contract
The `usage-analyzer` contract provides analytical capabilities:
- Comparing monthly usage patterns across time periods
- Calculating statistical metrics (averages, trends, variations)
- Identifying cost optimization opportunities
- Generating usage insights and recommendations
- Tracking savings goals and achievements

## Technical Architecture

### Blockchain Infrastructure
- **Platform**: Stacks Blockchain
- **Language**: Clarity Smart Contracts
- **Testing**: Clarinet Framework
- **Deployment**: Mainnet/Testnet compatible

### Data Structures
- **Bill Records**: Unique identifiers with consumption and cost data
- **Usage Metrics**: Statistical analysis of consumption patterns
- **Provider Data**: Utility company information and service plans
- **Time Series**: Historical data with timestamp indexing
- **Analytics**: Calculated insights and recommendations

### Utility Types Supported
- **Electricity**: kWh consumption, peak/off-peak rates, solar credits
- **Water**: Gallons/liters consumed, sewer charges, conservation tiers
- **Natural Gas**: Therms/cubic meters, seasonal pricing variations
- **Internet**: Data usage, speed plans, additional fees

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Node.js for development tooling

### Installation
```bash
git clone https://github.com/monicacruiz522-cmyk/Utility-Bill-Tracker.git
cd Utility-Bill-Tracker
npm install
```

### Development
```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet deploy --network devnet
```

## Usage Examples

### Recording Bills
Users can record their monthly utility bills by calling the `log-bill` function with consumption data, costs, and billing period information. The system automatically calculates derived metrics and stores the data immutably.

### Analyzing Usage
The usage analyzer provides functions to compare consumption across months, calculate averages, and identify trends. Users can query their data to understand seasonal patterns and cost fluctuations.

### Cost Optimization
By analyzing historical data, users can identify opportunities to reduce costs through usage optimization, plan changes, or energy efficiency improvements.

## Smart Contract Functions

### Bill Logger
- `log-bill`: Record a new utility bill entry
- `update-bill`: Modify existing bill information (if within correction period)
- `get-bill`: Retrieve specific bill record by ID
- `get-user-bills`: List all bills for a user
- `get-bills-by-type`: Filter bills by utility type
- `get-bills-by-period`: Query bills within date range

### Usage Analyzer
- `calculate-monthly-average`: Compute average consumption/cost per month
- `compare-periods`: Compare usage between two time periods
- `identify-trends`: Analyze consumption trends over time
- `get-usage-insights`: Generate recommendations for cost savings
- `track-savings-goals`: Monitor progress toward efficiency targets
- `calculate-peak-usage`: Identify highest consumption periods

## Data Privacy & Security

- All user data is associated with their Stacks address
- Contract functions include proper access controls
- Input validation prevents malformed data storage
- Read-only functions for safe data retrieval
- Personal consumption data remains user-controlled

## Use Cases

### Individual Households
- Track family utility expenses and identify savings opportunities
- Monitor the impact of energy-efficient appliances
- Set and track monthly budget goals
- Compare costs across different utility providers

### Property Managers
- Monitor utility costs across multiple properties
- Identify maintenance issues through usage anomalies
- Benchmark property efficiency performance
- Track tenant utility usage patterns

### Energy Consultants
- Analyze client consumption patterns
- Demonstrate savings from efficiency improvements
- Provide data-driven recommendations
- Track ROI from energy-saving investments

## Future Enhancements

- Integration with smart meter APIs for automatic data import
- Predictive analytics for future consumption forecasting
- Carbon footprint calculation and tracking
- Social features for neighborhood consumption comparisons
- Integration with utility provider billing systems
- Mobile app for easy bill entry and analysis
- Automated alerts for unusual usage patterns
- Integration with home automation systems

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with comprehensive tests
4. Submit a pull request
5. Follow code review process

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or contributions, please visit our GitHub repository or contact the development team.

---

*Empowering users to take control of their utility costs through blockchain-powered tracking and analysis.*