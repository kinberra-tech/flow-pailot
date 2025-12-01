# FlowPilot Mobile Travel Planning App

## Overview
FlowPilot is a mobile-first travel planning and document management application that helps users organize their trips. The app features enhanced trip tracking with countdown timers, comprehensive checklist management, and detailed segment planning for multi-leg journeys with a mandatory document-first onboarding approach that extracts trip data automatically and generates segments immediately.

## Core Features

### Travel Planning
- Create and manage travel itineraries with destinations, dates, and activities
- Each itinerary includes trip type (Business, Holiday, Family, etc.) and directionality (oneWay or return)
- Automatic destination image sourcing based on main destination city or country
- Add and organize travel documents (tickets, reservations, important notes)
- View itinerary in a clean, mobile-optimized timeline format with trip overview header
- Edit and update trip details and documents with intuitive edit mode toggling
- Calculate and display days remaining until trip departure
- Optional departure date that defaults to first segment's departure date if not specified
- Delete trips with secure confirmation modal from dashboard

### Document Upload System
- Upload travel documents (boarding passes, tickets, railcards, PDFs, images, QR codes) at any stage of trip planning
- Support for PDF, PNG, JPG, and QR image formats using existing attachment components
- Document upload available during trip creation phase via DocumentUploadOnboarding
- Document upload available within existing trips and segments for ongoing management
- Re-sync trips after document uploads to maintain consistent state

### Document-First Onboarding Flow with Automatic Segment Generation
- New trip creation begins with mandatory Document Upload phase
- Upload screen prompts users to upload boarding passes, train tickets, railcards, or any relevant travel files
- Brief instruction modal: "Upload your main travel documents first — FlowPilot will extract trip details and create segments automatically"
- Automatic data extraction runs after document uploads are completed
- Backend extracts metadata including departure/arrival cities, dates, transport identifiers from uploaded documents
- **Automatic segment creation immediately follows successful data extraction**
- Backend automatically generates initial segments based on extracted travel data from uploaded documents
- Generated segments include origin/destination cities, transport modes, dates, and identifiers found in documents
- Journey state tracks completion of upload, extraction, and automatic segment generation phases
- **Automatic navigation to SegmentPlanner after successful extraction and segment generation**
- **TripDetailView automatically transitions from DocumentUploadOnboarding to SegmentPlanner component when extractionPhaseCompleted = true and segmentGenerationPhaseCompleted = true**
- **Loading states display "Generating your segments..." during the transition between upload completion and segment display**
- **SegmentPlanner is visible by default immediately after extraction without requiring manual refresh or navigation**
- Full trip customization unlocked after initial document upload, extraction, and automatic segment generation
- Clear status indicators showing "Extracting Data & Creating Segments..." or "Segments Created Successfully — Review Your Trip"

### Trip Creation Flow Enhancement
- Trip creation from Dashboard requires completion of document upload and extraction before accessing planner
- Create Trip button initiates document-first flow that must be completed before manual segment editing
- Trips with incomplete extraction and segment generation are clearly marked and cannot advance to planner phase
- Extraction and automatic segment generation pipeline runs automatically when documents are uploaded during onboarding
- Users cannot bypass document upload, extraction, and automatic segment generation requirements

### Trip Editing System
- Edit existing trip details directly from Trip Detail View with "Edit Trip" action
- Modify trip type, destinations, dates, and segments with intuitive interface
- Mode toggling between view and edit states with clear visual indicators
- Autosave confirmation for changes made during editing
- Mobile-optimized editing interface that fits within existing navigation structure

### Trip Management
- Secure trip deletion from dashboard journey list with confirmation modal
- Immediate reflection of deletions in dashboard and backend
- Trip state synchronization after uploads, edits, or deletions
- Consistent state management across UI and backend operations

### Segment Planning System
- Review, modify, and delete automatically generated segments from document extraction
- Create additional travel segments for multi-leg journeys beyond those auto-generated
- Each segment includes origin/destination cities and countries, transport mode, and timing
- Support for various transport modes (flight, bus, train) with optional identifiers
- Track boarding pass references and travel documents used per segment
- Record luggage details including dimensions and weight for each segment
- Mark segments as completed during travel
- Sequential ordering of segments within a journey
- Mobile-optimized segment list with transport mode icons
- Warning indicators for missing required segment information
- Initial segments are automatically created from extracted document data during onboarding
- Full segment editing capabilities available after automatic generation completes
- **Segments are immediately displayed in SegmentPlanner after successful generation without requiring user navigation**

### Segment Attachment Management
- Upload and store attachments (PDFs, images, QR codes) for each travel segment
- View attachments directly within segment cards using inline document viewer or modal preview
- Support for common file formats including PDF, PNG, JPEG, and QR code images
- Add new attachments during active travel through "Add Attachment" button in Live Trip view
- Display file type icons to identify document types (PDF, image, QR)
- Pinch-to-zoom capability for mobile document viewing
- QR code rendering for scanned railcards, boarding passes, and vouchers

### Dashboard and Trip Management
- Central trip hub displaying all user itineraries
- Prominent "Create Trip" call-to-action button that initiates document-first flow
- Trip cards showing automatically sourced destination images as backgrounds
- Each trip card displays destination name, trip type, directionality, and countdown timer
- Tap to open detailed trip view
- Trip deletion option with secure confirmation
- Two main navigation tabs: "My Trips" and "Live Trip"
- Clear indicators for trips with pending extraction and segment generation status

### Trip Overview Header
- Sticky header component at top of trip detail view
- Prominently displays days-to-go counter with color coding (red/orange for <3 days)
- Shows trip summary including start/end dates, key destinations, and times
- Mobile-optimized with large text and light shadow styling

### Trip Activation System
- "Start Trip" button prominently displayed on trip overview screen
- Pre-launch validation ensuring all mandatory preparation checklist items are completed
- Journey state tracking (planning, in progress, completed)
- Trip activation only allowed when all required preparations are verified

### Live Trip Tab
- Active travel interface for managing ongoing journeys
- Real-time segment progress tracking and completion status
- Integrated attachment viewer for accessing travel documents during the trip
- Inline attachment management with "Add Attachment" functionality
- Document preview with smooth overlay and mobile-optimized viewing
- File type identification with appropriate icons for PDFs, images, and QR codes
- Digital wallet functionality for storing and accessing all travel documents

### Checklist Management
- Preparation checklist for trip planning tasks with mandatory item flagging
- Packing checklist with optional item categories
- Context-based suggestions based on destination climate
- Persistent luggage information display (weight limits, restrictions)
- Add, edit, and mark items as completed
- Enhanced persistence allowing suggested items to remain available for re-addition
- Clear distinction between used items and available suggestions
- Both checklists are editable and persistent
- Checklist access unlocked after document upload, extraction, and automatic segment generation completion

## User Interface
- Mobile-first responsive design optimized for phone screens
- Clean, intuitive navigation with smooth transitions
- Clear visual hierarchy emphasizing readability
- Touch-friendly interface elements
- Sticky trip overview header with countdown functionality
- Color-coded urgency indicators for approaching departure dates
- Interactive segment planner with transport mode icons and status indicators
- Warning banners for incomplete segment information
- Inline document viewer with pinch-to-zoom capability
- File type icons for attachment identification
- Smooth overlay modals for document preview
- Document upload onboarding screen integrated at top of Planner tab with extraction and segment generation status
- **Automatic transition from DocumentUploadOnboarding to SegmentPlanner after successful segment generation**
- **Loading states with "Generating your segments..." feedback during transition**
- **Immediate display of generated segments without manual navigation or refresh**
- Clear status indicators for extraction and automatic segment generation progress
- Edit mode toggling with clear visual indicators for trip editing
- Confirmation modals for trip deletion with secure user experience
- Pending extraction and segment generation status indicators on dashboard and trip cards
- English language interface

## Backend Data Storage
- User travel itineraries with destinations, dates, activities, documents, trip type, directionality, and auto-generated destination image references
- Detailed travel segments with origin/destination, transport details, luggage information, completion status, and file attachments
- Segment-level attachment storage with file names, types, and binary data
- Journey-level attachment storage for onboarding document uploads
- Preparation and packing checklists with completion status, categories, and mandatory item flags
- User preferences for travel planning
- Journey state tracking (planning, in progress, completed) including upload, extraction, and automatic segment generation phase completion status
- Extracted trip metadata from document parsing including cities, dates, transport identifiers
- Auto-generated segments created from extracted document data

## Backend Operations
- Calculate days-to-go based on itinerary start date (or first segment date) and current UTC date
- Automatic destination image sourcing from third-party APIs based on city/country
- Store and retrieve user itineraries, documents, segments, checklists, and attachments
- Handle file upload and storage for both journey-level and segment-level attachments
- Serve attachment files for viewing and download
- Manage user travel data and preferences
- Provide context-based checklist suggestions based on destination climate
- Validate trip activation requirements against preparation checklist completion
- Track and validate document upload, extraction, and automatic segment generation phase completion for journey onboarding
- Update existing journey data including trip details, segments, and documents
- Delete journey data and associated attachments securely
- Maintain data consistency during trip modifications and deletions
- Document data extraction pipeline that parses uploaded files and extracts trip metadata
- Automatic segment generation from extracted document data including origin/destination cities, transport modes, dates, and identifiers
- Create initial segments immediately after successful data extraction during onboarding flow
- Extraction and segment generation status tracking and validation before allowing access to planner screens
- Segment sequencing and association with parent journeys
- Automatic population of trip and segment fields from extracted document data
