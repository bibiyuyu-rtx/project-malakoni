# Skill: Generate Feasibility Report (PDF)

## Description
Generates comprehensive feasibility report for construction projects with technical and economic analysis. Outputs PDF with conclusion.

## How to Use
```
User: Create feasibility report for project "New Substation JKT-01", estimated load 5MW, location TRANS-AREA-5
```

## Instructions for AI
1. Collect: project_name, location, load_requirement, voltage_level, project_type
2. Perform technical analysis:
   - Load requirement calculation
   - Voltage level selection
   - Equipment specifications
   - Route/route planning
   - Environmental considerations
3. Perform economic analysis:
   - Capital cost estimation
   - Operating cost estimation
   - Revenue projection (if applicable)
   - ROI calculation
   - Payback period
   - NPV calculation
   - IRR estimation
4. Generate conclusion: RECOMMENDED | NOT_RECOMMENDED | NEEDS_REVISION
5. Store in construction_projects table
6. Generate and store PDF path

## Required Fields
- project_name (required): Unique project name
- project_code (required): Unique identifier (format: PROJ-XXXX)
- location (required): GEOMETRY point or address
- region_code (auto): From user
- project_type (required): NEW_INSTALLATION | UPGRADE | REPLACEMENT
- technical_specs (required): {load_requirement, voltage_level, capacity}
- economic_analysis (generated): {roi, payback_period, npv, irr}
- created_by (auto): Current user

## Technical Analysis
```
Load Requirement Analysis:
- Current load (existing demand): From database
- Future load (projected): User input
- Growth factor: 1.5% annually
- Peak demand buffer: 20%

Voltage Level Selection:
- < 1MW → 380V
- 1-10MW → 6600V
- > 10MW → 20000V
```

## Economic Analysis
```
CAPEX:
- Equipment cost: Based on load requirement
- Installation cost: $50,000/km (average)
- Permits and compliance: 15% of equipment
- Contingency: 10% of total

OPEX (Annual):
- Maintenance: 2% of CAPEX
- Energy losses: Calculated from distance
- Personnel: Fixed per substation

ROI:
- Annual savings/Revenue
- Simple ROI = (Annual Benefit / CAPEX) × 100
- Payback Period = CAPEX / Annual Net Benefit
```

## Conclusion Template
```markdown
## CONCLUSION

Based on technical and economic analysis:

### Technical Viability: ✓ APPROVED
- Load requirement: Within capacity
- Voltage selection: Appropriate
- Equipment availability: Confirmed

### Economic Viability: ✓ APPROVED  
- ROI: 18.5%
- Payback Period: 5.4 years
- NPV @ 10%: $2.3M (positive)

### Overall Recommendation: RECOMMENDED

This project is recommended for approval with the following considerations:
1. ...
2. ...

Prepared by: [User Name]
Date: [Current Date]
Region: [User Region]
```

## PDF Generation
- Use PDF generation library (e.g., puppeteer, pdfkit)
- Include: Header, Executive Summary, Technical Analysis, Economic Analysis, Conclusion
- Store path in construction_projects.pdf_path
