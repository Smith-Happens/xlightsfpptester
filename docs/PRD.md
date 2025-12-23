# Product Requirements Document: FPP Mobile Tester

**Version:** 1.0
**Date:** 2025-12-23
**Status:** Draft (Phase 2 - Discovery)
**Project Code:** xlights-fpp-tester

---

## Section 0: Executive Summary

### Vision
Enable field technicians to test Christmas light displays from a mobile phone, replacing the cumbersome laptop + xLights workflow with a streamlined, prop-centric testing interface.

### Problem Statement
Currently, testing individual props in a Christmas light display requires:
1. Bringing a laptop to the field
2. Opening xLights (complex sequencing software)
3. Navigating through hundreds of features unrelated to testing
4. Walking back and forth between laptop and display

This workflow is:
- **Physically awkward**: Laptop is heavy and requires both hands
- **Inefficient**: xLights has 100+ features; testing needs 3-4 actions
- **Weather-sensitive**: Laptop screens don't work well in cold/dark conditions

### Solution
A Progressive Web App (PWA) that:
- Runs on mobile phones
- Imports prop definitions from xLights
- Provides one-tap testing of any prop
- Communicates directly with FPP controllers via REST API

### Success Metrics
- **Primary**: Time to test a prop reduced from 60s → 5s
- **Adoption**: 100% of field testing done via phone within 1 month
- **Reliability**: 99% successful prop tests (when controller is online)

---

## Section 1: System Context & Layers

### L0: Problem Domain
Christmas light displays controlled by Falcon Player (FPP) controllers, configured via xLights sequencing software.

### L1: System Boundary
**IN SCOPE:**
- Mobile interface for testing props
- Import of xLights model definitions
- Communication with FPP controllers (REST API)
- Test pattern execution (solid colors, effects)

**OUT OF SCOPE:**
- Sequencing/animation creation (use xLights)
- FPP configuration/setup (use FPP web UI)
- Multi-controller prop coordination
- Remote access (VPN/internet) - local network only

### L2: Containers
```
[Mobile PWA] → [Local Storage] → [FPP REST APIs]
                     ↓
         [xLights Model Export (one-time)]
```

### L3: Components
- **Prop Selector**: UI for browsing/searching props
- **Test Controller**: Sends patterns to FPP API
- **Model Importer**: Parses xLights export files
- **Controller Manager**: Tracks FPP devices and status

### L4: Technology Stack
- **Frontend**: HTML5, CSS3, Vanilla JavaScript (PWA)
- **Storage**: IndexedDB (offline prop definitions)
- **Network**: Fetch API (HTTP requests to FPP)
- **Deployment**: Static hosting (GitHub Pages, Netlify, or local file)

### L5: External Dependencies
- **FPP REST API**: http://{controller-ip}/api/
- **xLights**: Model export (.xmodel or JSON format)

---

## Section 2: User Personas

### Persona 1: Field Technician (Primary)
**Profile:**
- Name: Alex
- Role: Display installer/troubleshooter
- Context: Walking around outdoor display in cold weather
- Tech comfort: Moderate

**Jobs-to-be-Done:**
1. Verify newly installed prop is wired correctly
2. Identify which prop corresponds to controller port
3. Quickly cycle through props to find faulty connections

**Pain Points:**
- Laptop won't fit in pocket
- Touch-unfriendly xLights UI
- Too many clicks to test one prop

**Success Scenario:**
- Pull phone from pocket
- Tap "Candy Cane 1"
- Tap "White"
- Lights come on (or don't, indicating issue)
- Total time: < 5 seconds

### Persona 2: Setup Engineer (Secondary)
**Profile:**
- Name: Jordan
- Role: Display designer
- Context: Initial configuration at desk, then field verification
- Tech comfort: High

**Jobs-to-be-Done:**
1. Verify xLights channel mappings are correct
2. Test all props systematically before show goes live
3. Document which props are on which controllers

**Pain Points:**
- xLights is open for editing, can't also use for testing
- Need to remember controller IPs and port numbers
- Hard to track "tested" vs. "not tested" props

**Success Scenario:**
- Import xLights models once
- Systematically test each prop with checklist
- Mark props as "verified"

---

## Section 3: Core Requirements (EARS Syntax)

### Functional Requirements

#### FR-1: Model Import
**WHEN** the user uploads an xLights model export file, the system **SHALL** parse prop definitions including name, controller IP, universe, start channel, and channel count.

**WHEN** parsing fails, the system **SHALL** display specific error message indicating which prop/field failed validation.

#### FR-2: Controller Discovery
**WHEN** the app loads, the system **SHALL** display all known FPP controllers with their online/offline status.

**WHERE** a controller is unreachable, the system **SHALL** show last-seen timestamp.

#### FR-3: Prop Selection
**UBIQUITOUS**: The system **SHALL** display props as a searchable, scrollable list organized by name.

**WHEN** the user types in search, the system **SHALL** filter props in real-time by name (case-insensitive, partial match).

#### FR-4: Test Pattern Execution
**WHEN** the user selects a test pattern, the system **SHALL** send the corresponding command to the FPP controller within 500ms.

**WHILE** a test is active, the system **SHALL** display visual feedback (button state, loading indicator).

**UNWANTED**: **IF** a controller is offline, the system **SHALL** prevent test execution and display error message.

#### FR-5: Test Patterns Available
**UBIQUITOUS**: The system **SHALL** support the following test patterns:
- Solid White (all pixels 100% white)
- Solid Red
- Solid Green
- Solid Blue
- Rainbow (color cycle)
- Chase (sequential pixel activation)
- Off (all pixels to 0)

#### FR-6: Offline Operation
**WHILE** disconnected from network, the system **SHALL** still display prop list (from cached data).

**WHEN** attempting test while offline, the system **SHALL** queue command for retry when connection returns.

### Non-Functional Requirements

#### NFR-1: Performance
**UBIQUITOUS**: The system **SHALL** respond to user interactions within 200ms (UI feedback).

**WHEN** sending test commands, the system **SHALL** complete HTTP request within 1000ms or timeout.

#### NFR-2: Mobile Optimization
**UBIQUITOUS**: The system **SHALL** provide touch-friendly targets (minimum 44x44 CSS pixels).

**UBIQUITOUS**: The system **SHALL** be responsive across phone screen sizes (320px - 428px width).

#### NFR-3: Reliability
**WHEN** a test command fails, the system **SHALL** retry up to 3 times with exponential backoff (100ms, 500ms, 2s).

**UBIQUITOUS**: The system **SHALL** gracefully handle FPP API errors without crashing.

---

## Section 4: Anti-Requirements

**NOT:**
- ❌ Sequencing/animation creation (use xLights)
- ❌ FPP controller configuration (use FPP web UI)
- ❌ Multi-user collaboration
- ❌ Cloud sync/backup
- ❌ Native iOS/Android apps (PWA only)
- ❌ Advanced effects editor
- ❌ Real-time pixel-level visualization
- ❌ Support for non-FPP controllers
- ❌ Remote access via internet/VPN (local network only)

---

## Section 5: User Flows

### Flow 1: Initial Setup (One-Time)
1. User opens app on phone
2. User clicks "Import xLights Models"
3. User selects .xmodel or JSON export file from phone storage
4. System parses file and displays prop count
5. System saves props to IndexedDB
6. User proceeds to Prop List

**Success**: Prop list populated
**Failure**: Parse error shown with line number/field

### Flow 2: Test a Prop (Primary Use Case)
1. User opens app (< 1s load from cache)
2. User sees prop list (sorted alphabetically)
3. User taps search and types "candy"
4. List filters to "Candy Cane 1", "Candy Cane 2"
5. User taps "Candy Cane 1"
6. Prop detail shows: Controller (F16V4), Port 2, Channels 1-150
7. User taps "White" button
8. System sends POST to http://10.50.0.3/api/command
9. Lights turn white
10. User taps "Off"

**Success**: Lights respond correctly
**Failure**: Controller offline → error toast shown

### Flow 3: Systematic Testing
1. User enables "Checklist Mode"
2. Each prop shows checkbox
3. User tests prop, checks box
4. Progress shown: "5/47 props tested"
5. Filter: "Show untested only"

---

## Section 6: Interface Contracts

### EXPORTS (What This System Provides)
```yaml
interfaces:
  - name: WebUI
    type: HTTP/HTML
    protocol: HTTPS
    consumers:
      - Mobile browsers (Chrome, Safari)
    data_out:
      - HTTP requests to FPP controllers
```

### IMPORTS (What This System Consumes)
```yaml
dependencies:
  - name: FPP REST API
    type: HTTP/JSON
    protocol: HTTP
    version: "Any FPP v3.x+"
    endpoints:
      - POST /api/command
      - GET /api/system/status
    authentication: None (local network trust)
    rate_limits: None expected

  - name: xLights Model Export
    type: File
    format: XML (.xmodel) or JSON
    version: "xLights 2023+"
    schema:
      - prop_name: string
      - controller_ip: string
      - universe: integer
      - start_channel: integer
      - channel_count: integer
```

---

## Section 7: Data Model

### Entity: Prop
```javascript
{
  "id": "uuid-v4",
  "name": "Candy Cane 1",
  "controller_ip": "10.50.0.3",
  "controller_name": "F16V4",
  "model_type": "F16V4",
  "port": 2,
  "universe": 6,
  "start_channel": 1,
  "channel_count": 150,
  "protocol": "DDP",
  "active": true,
  "last_tested": "2025-12-23T22:30:00Z",
  "tested": false
}
```

### Entity: Controller
```javascript
{
  "ip": "10.50.0.3",
  "name": "F16V4",
  "vendor": "Falcon",
  "model": "F16V4",
  "variant": "16 Local Ports + 2 Smart Receiver Chains",
  "status": "online|offline",
  "last_seen": "2025-12-23T22:30:00Z"
}
```

### Entity: TestPattern
```javascript
{
  "id": "white",
  "name": "Solid White",
  "fpp_command": {
    "command": "Set Channel Output",
    "args": {
      "channel": "{start_channel}",
      "value": 255,
      "count": "{channel_count}"
    }
  }
}
```

---

## Section 8: Technical Approach

### Architecture Overview
Progressive Web App (PWA) architecture for:
- **Cross-platform**: Works on iOS and Android
- **No app store**: Install via browser
- **Offline-first**: Service worker caching
- **Low latency**: Direct controller communication

### Key Technologies
| Component | Technology | Rationale |
|-----------|-----------|-----------|
| Frontend | Vanilla JS + CSS | No build step, simple deployment |
| Storage | IndexedDB | Large data, structured queries |
| HTTP Client | Fetch API | Native, promise-based |
| UI Framework | None (custom) | Reduce dependencies, small bundle |
| PWA | Service Worker | Offline support, installable |

### FPP API Integration
**Endpoint**: `http://{controller_ip}/api/command`

**Example Request**:
```json
POST /api/command
{
  "command": "Set Channel Output",
  "args": {
    "channel": 1,
    "value": 255,
    "count": 150
  }
}
```

**Response**:
```json
{
  "status": "success"
}
```

### xLights Model Export Format
Research needed: Determine exact format of xLights export. Likely XML with structure:
```xml
<models>
  <model name="Candy Cane 1"
         controller="10.50.0.3"
         port="2"
         universe="6"
         startChannel="1"
         channelCount="150" />
</models>
```

---

## Section 9: Constraints

### Technical Constraints
- **Network**: Local WiFi only (10.50.0.x)
- **Controllers**: FPP v3.x+ with REST API
- **Phone**: Modern browser (Chrome 90+, Safari 14+)
- **File size**: xLights export < 5MB

### Business Constraints
- **Budget**: $0 (self-hosted, no cloud costs)
- **Timeline**: MVP in 1 week
- **Support**: Single user (no multi-tenant)

### Regulatory Constraints
- None (personal use, local network)

---

## Section 10: Assumptions

1. xLights has model export feature (VALIDATED)
2. FPP REST API supports test pattern commands (TO VERIFY)
3. Phone and controllers on same WiFi network (VALIDATED)
4. Static IP addresses for controllers (VALIDATED)
5. No FPP authentication required (TO VERIFY)
6. xLights export includes controller IP mapping (TO VERIFY)
7. Single-controller props only (VALIDATED)
8. Test patterns can be expressed as channel value arrays (TO VERIFY)

---

## Section 11: Risks

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| xLights export format undocumented | Medium | High | Early spike: export sample file, inspect format |
| FPP API lacks test pattern support | Low | High | Fallback: Send raw channel data via DDP |
| PWA install fails on iOS | Low | Medium | Graceful degradation: works as web app |
| IndexedDB quota exceeded | Low | Low | Limit to 1000 props, clear old data |
| Controller IP changes (DHCP) | Medium | Medium | Manual IP entry option, DHCP reservation docs |
| Network latency > 1s | Low | Medium | Timeout handling, retry logic |

---

## Section 12: Success Metrics

### Primary Metrics
- **Test Time**: Average time from app open → lights respond < 10s (target: 5s)
- **Adoption Rate**: % of tests done via phone vs. laptop (target: 100%)
- **Reliability**: % of test commands that succeed when controller online (target: 99%)

### Secondary Metrics
- **Prop Coverage**: % of props tested before show opens (target: 100%)
- **Error Rate**: % of failed imports or API calls (target: < 1%)
- **User Satisfaction**: Self-reported ease of use (target: "much better than laptop")

### Measurement Plan
- Browser console logs (test command timing)
- IndexedDB analytics (prop test count, timestamp)
- Manual tracking: Laptop usage vs. phone usage

---

## Section 13: Milestones

### Phase 1: Research & Validation (Week 1)
- [ ] Export sample xLights model file
- [ ] Inspect format, document schema
- [ ] Test FPP REST API with curl/Postman
- [ ] Validate test pattern commands

### Phase 2: MVP Implementation (Week 2)
- [ ] Build prop list UI
- [ ] Implement xLights import parser
- [ ] Build test pattern buttons
- [ ] Integrate FPP API calls

### Phase 3: Polish & Deploy (Week 3)
- [ ] Add search/filter
- [ ] Implement offline mode (service worker)
- [ ] Add error handling and retry logic
- [ ] Deploy to static hosting

### Phase 4: Field Testing (Week 4)
- [ ] Test on actual display
- [ ] Gather feedback
- [ ] Fix bugs
- [ ] Document usage

---

## Section 14: Open Questions

1. **xLights Export Format**: What is the exact XML/JSON schema? Does it include controller IPs?
2. **FPP API Coverage**: Which test patterns are supported natively? Do we need raw channel control?
3. **Authentication**: Do any of the 10 FPPs have auth enabled?
4. **Model Naming**: Are xLights model names unique? Any naming conventions?
5. **Channel Protocol**: Is DDP the only protocol, or also E1.31/ArtNet?
6. **Offline Mode**: Should app work 100% offline after initial import?

---

## Section 15: Future Potential (Out of Scope for MVP)

### Phase 2 Features (After MVP)
- **Grouping**: Organize props by location ("Front Yard", "Roofline")
- **Favorites**: Quick access to frequently tested props
- **History**: Show last 10 tested props
- **Bulk Testing**: Test all props in a group sequentially

### Phase 3 Features (Nice to Have)
- **Custom Patterns**: User-defined RGB color sequences
- **Diagnostics**: Pixel count verification, voltage monitoring
- **Scheduling**: Auto-test all props at 6pm daily
- **Multi-Controller Coordination**: Test mega-tree spanning 3 controllers

### Phase 4 Features (Future Vision)
- **Remote Access**: VPN support for testing from anywhere
- **Collaboration**: Share prop definitions with team
- **Integration**: Trigger tests from xLights scheduler
- **Analytics**: Track prop failure rates over season

---

## Section 16: Dependencies & Integration

### Upstream Dependencies
| Dependency | Type | Criticality | Mitigation |
|------------|------|-------------|------------|
| xLights export | Data source | HIGH | Manual entry fallback |
| FPP REST API | Service | HIGH | Direct DDP fallback |
| Local WiFi | Network | HIGH | Document network requirements |

### Downstream Consumers
None (leaf system)

### Integration Points
```
[FPP Mobile Tester] ──import──> [xLights Export File]
                     ──HTTP───> [FPP Controller 1..10]
```

---

## Section 17: Test Strategy

### Unit Tests
- **Model Importer**: Parse valid/invalid xLights exports
- **Controller Manager**: Track online/offline status
- **Test Pattern Builder**: Generate correct FPP API payloads

### Integration Tests
- **FPP API**: Send test commands to real/mock FPP
- **IndexedDB**: Store and retrieve props
- **Service Worker**: Offline mode behavior

### End-to-End Tests
- **Full Flow**: Import → Select Prop → Test → Verify API call
- **Error Handling**: Offline controller, invalid file, network timeout

### Manual Testing
- **Field Test**: Use on actual display with 10 controllers
- **Cross-Browser**: Test on iOS Safari, Android Chrome
- **Performance**: Measure test time on slow network

---

## Section 18: Deployment & Operations

### Deployment Strategy
**Option 1: GitHub Pages** (Recommended)
- Push to `gh-pages` branch
- Access via https://{user}.github.io/fpp-tester
- Free, automatic HTTPS

**Option 2: Local File**
- Save as `index.html` + assets
- Open directly from phone storage
- No network dependency for app itself

**Option 3: Self-Hosted**
- Nginx/Apache on Raspberry Pi (10.50.0.1)
- Access via http://10.50.0.1/fpp-tester
- Lowest latency (same network)

### Monitoring
- **Error Logging**: Console logs stored in IndexedDB
- **Health Check**: Ping all controllers on app load
- **Usage Stats**: Test count per session (local only)

### Maintenance
- **Updates**: Manual (user downloads new version)
- **Backup**: Export prop config as JSON (download to phone)
- **Support**: Single user (self-support)

---

## Section 19: Compliance & Standards

**Not Applicable** - Personal use, local network, no regulatory requirements.

---

## Appendix A: Architecture Diagrams

### C4 Context Diagram
See: `docs/context-diagram.dot`

### C4 Container Diagram
See: `docs/container-diagram.dot`

---

## Appendix B: Glossary

| Term | Definition |
|------|------------|
| **FPP** | Falcon Player Protocol - Christmas light controller software |
| **xLights** | Open-source sequencing software for Christmas light shows |
| **Prop** | Individual display element (e.g., candy cane, tree, roofline section) |
| **Universe** | Logical grouping of DMX/pixel channels (typically 512 channels) |
| **DDP** | Distributed Display Protocol - Ethernet-based pixel control |
| **PWA** | Progressive Web App - Installable web application |
| **Service Worker** | Browser API for offline caching and background sync |

---

## Appendix C: References

- FPP Documentation: https://falconchristmas.github.io/fpp/
- xLights Documentation: https://manual.xlights.org/
- FPP REST API: http://{controller-ip}/api/help
- PWA Checklist: https://web.dev/pwa-checklist/

---

**End of PRD**

**Phase**: 2 - Discovery
**Status**: ready-for-validation
**Diagrams**: C4 Context ✓, C4 Container ✓
**Next**: Human review → Phase 3 (PRD Validation)
