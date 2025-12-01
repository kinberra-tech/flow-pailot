import AccessControl "authorization/access-control";
import Principal "mo:base/Principal";
import OrderedMap "mo:base/OrderedMap";
import Debug "mo:base/Debug";
import Time "mo:base/Time";
import Array "mo:base/Array";
import MixinStorage "blob-storage/Mixin";
import Storage "blob-storage/Storage";
import Int "mo:base/Int";
import OutCall "http-outcalls/outcall";



actor {
  // Initialize the user system state
  let accessControlState = AccessControl.initState();

  // Initialize auth (first caller becomes admin, others become users)
  public shared ({ caller }) func initializeAccessControl() : async () {
    AccessControl.initialize(accessControlState, caller);
  };

  public query ({ caller }) func getCallerUserRole() : async AccessControl.UserRole {
    AccessControl.getUserRole(accessControlState, caller);
  };

  public shared ({ caller }) func assignCallerUserRole(user : Principal, role : AccessControl.UserRole) : async () {
    // Admin-only check happens inside assignRole
    AccessControl.assignRole(accessControlState, caller, user, role);
  };

  public query ({ caller }) func isCallerAdmin() : async Bool {
    AccessControl.isAdmin(accessControlState, caller);
  };

  public type UserProfile = {
    name : Text;
    // Other user metadata if needed
  };

  transient let principalMap = OrderedMap.Make<Principal>(Principal.compare);
  var userProfiles = principalMap.empty<UserProfile>();

  public query ({ caller }) func getCallerUserProfile() : async ?UserProfile {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view profiles");
    };
    principalMap.get(userProfiles, caller);
  };

  public query ({ caller }) func getUserProfile(user : Principal) : async ?UserProfile {
    if (caller != user and not AccessControl.isAdmin(accessControlState, caller)) {
      Debug.trap("Unauthorized: Can only view your own profile");
    };
    principalMap.get(userProfiles, user);
  };

  public shared ({ caller }) func saveCallerUserProfile(profile : UserProfile) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can save profiles");
    };
    userProfiles := principalMap.put(userProfiles, caller, profile);
  };

  // Storage for travel documents
  let storage = Storage.new();
  include MixinStorage(storage);

  // Journey types
  public type Journey = {
    id : Text;
    tripType : Text;
    directionality : Directionality;
    destinationImageRef : ?Text;
    destinations : [Destination];
    documents : [TravelDocument];
    activities : [Activity];
    segments : [Segment];
    createdAt : Time.Time;
    updatedAt : Time.Time;
    departureDate : ?Time.Time;
    state : JourneyState;
    uploadPhaseCompleted : Bool;
    extractionPhaseCompleted : Bool;
    segmentGenerationPhaseCompleted : Bool;
  };

  public type Directionality = {
    #oneWay;
    #roundTrip;
  };

  public type JourneyState = {
    #planning;
    #inProgress;
    #completed;
  };

  public type Destination = {
    name : Text;
    arrivalDate : Time.Time;
    departureDate : Time.Time;
  };

  public type TravelDocument = {
    id : Text;
    name : Text;
    file : Storage.ExternalBlob;
    type_ : Text;
  };

  public type Activity = {
    name : Text;
    date : Time.Time;
    location : Text;
  };

  // Segment types
  public type Segment = {
    segmentId : Text;
    originCity : Text;
    originCountry : Text;
    destinationCity : Text;
    destinationCountry : Text;
    transportMode : Text;
    transportIdentifier : ?Text;
    boardingPassRef : ?Text;
    documentUsed : ?Text;
    luggageDetails : ?LuggageDetails;
    departureDate : Time.Time;
    arrivalDate : Time.Time;
    completed : Bool;
    attachments : [Attachment];
  };

  public type LuggageDetails = {
    dimensions : ?Text;
    weightKg : ?Nat;
  };

  public type Attachment = {
    name : Text;
    file : Storage.ExternalBlob;
    type_ : Text;
  };

  // Checklist types
  public type ChecklistItem = {
    id : Text;
    item : Text;
    completed : Bool;
    mandatory : Bool;
  };

  public type PackingChecklistItem = {
    id : Text;
    item : Text;
    completed : Bool;
    category : ?Text;
  };

  // User preferences
  public type UserPreferences = {
    recommendationTypes : [Text];
    frequency : Nat;
  };

  // Storage maps
  var journeys = principalMap.empty<[Journey]>();
  var preferences = principalMap.empty<UserPreferences>();
  var preparationChecklists = principalMap.empty<[ChecklistItem]>();
  var packingChecklists = principalMap.empty<[PackingChecklistItem]>();

  // Journey management
  public shared ({ caller }) func saveJourney(journey : Journey) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can save journeys");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
    journeys := principalMap.put(journeys, caller, Array.append(userJourneys, [journey]));
  };

  public shared ({ caller }) func updateJourney(journey : Journey) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can update journeys");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journey.id });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journey.id) {
          journey;
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };

  public shared ({ caller }) func deleteJourney(journeyId : Text) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can delete journeys");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    let filteredJourneys = Array.filter<Journey>(
      userJourneys,
      func(j) { j.id != journeyId },
    );
    journeys := principalMap.put(journeys, caller, filteredJourneys);
  };

  public query ({ caller }) func getJourneys() : async [Journey] {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view journeys");
    };
    switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
  };

  public query ({ caller }) func getJourney(journeyId : Text) : async ?Journey {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view journeys");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
    Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
  };

  // Document upload phase management
  public shared ({ caller }) func completeUploadPhase(journeyId : Text) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can complete upload phase");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journeyId) {
          {
            j with
            uploadPhaseCompleted = true;
            updatedAt = Time.now();
          };
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };

  public query ({ caller }) func isUploadPhaseCompleted(journeyId : Text) : async Bool {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can check upload phase status");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
    let journey = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    switch (journey) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?j) {
        return j.uploadPhaseCompleted;
      };
    };
  };

  // Extraction phase management
  public shared ({ caller }) func completeExtractionPhase(journeyId : Text) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can complete extraction phase");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journeyId) {
          {
            j with
            extractionPhaseCompleted = true;
            updatedAt = Time.now();
          };
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };

  public query ({ caller }) func isExtractionPhaseCompleted(journeyId : Text) : async Bool {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can check extraction phase status");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
    let journey = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    switch (journey) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?j) {
        return j.extractionPhaseCompleted;
      };
    };
  };

  // Segment generation phase management
  public shared ({ caller }) func completeSegmentGenerationPhase(journeyId : Text) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can complete segment generation phase");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journeyId) {
          {
            j with
            segmentGenerationPhaseCompleted = true;
            updatedAt = Time.now();
          };
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };

  public query ({ caller }) func isSegmentGenerationPhaseCompleted(journeyId : Text) : async Bool {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can check segment generation phase status");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
    let journey = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    switch (journey) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?j) {
        return j.segmentGenerationPhaseCompleted;
      };
    };
  };

  // Checklist management
  public shared ({ caller }) func savePreparationChecklist(items : [ChecklistItem]) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can save checklists");
    };
    preparationChecklists := principalMap.put(preparationChecklists, caller, items);
  };

  public query ({ caller }) func getPreparationChecklist() : async [ChecklistItem] {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view checklists");
    };
    switch (principalMap.get(preparationChecklists, caller)) {
      case null [];
      case (?existing) existing;
    };
  };

  public shared ({ caller }) func savePackingChecklist(items : [PackingChecklistItem]) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can save checklists");
    };
    packingChecklists := principalMap.put(packingChecklists, caller, items);
  };

  public query ({ caller }) func getPackingChecklist() : async [PackingChecklistItem] {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view checklists");
    };
    switch (principalMap.get(packingChecklists, caller)) {
      case null [];
      case (?existing) existing;
    };
  };

  // User preferences management
  public shared ({ caller }) func savePreferences(prefs : UserPreferences) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can save preferences");
    };
    preferences := principalMap.put(preferences, caller, prefs);
  };

  public query ({ caller }) func getPreferences() : async ?UserPreferences {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view preferences");
    };
    principalMap.get(preferences, caller);
  };

  // Calculate days to go for a trip - public utility function, no auth required
  // This is a pure calculation that doesn't access user data
  public query func calculateDaysToGo(startDate : Time.Time) : async Nat {
    let now = Time.now();
    let diff = startDate - now;
    let days = diff / 86400000000000; // Convert nanoseconds to days
    Int.abs(days);
  };

  // Automatic destination image sourcing
  // CRITICAL: transform function must NOT have authorization checks
  // It is called by the IC system during HTTP outcalls, not by end users
  public query func transform(input : OutCall.TransformationInput) : async OutCall.TransformationOutput {
    OutCall.transform(input);
  };

  public shared ({ caller }) func fetchDestinationImage(destination : Text) : async Text {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can fetch destination images");
    };
    let url = "https://api.unsplash.com/photos/random?query=" # destination # "&client_id=YOUR_UNSPLASH_API_KEY";
    await OutCall.httpGetRequest(url, [], transform);
  };

  // Start trip functionality
  public shared ({ caller }) func startTrip(journeyId : Text) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can start trips");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    // Check if all mandatory preparation checklist items are completed
    let checklist = switch (principalMap.get(preparationChecklists, caller)) {
      case null [];
      case (?existing) existing;
    };
    let incompleteMandatoryItems = Array.filter<ChecklistItem>(
      checklist,
      func(item) { item.mandatory and not item.completed },
    );
    if (incompleteMandatoryItems.size() > 0) {
      Debug.trap("Cannot start trip: Mandatory preparation items are incomplete");
    };
    
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journeyId) {
          {
            j with
            state = #inProgress;
            updatedAt = Time.now();
          };
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };

  // Attachment management for segments
  public shared ({ caller }) func addSegmentAttachment(journeyId : Text, segmentId : Text, attachment : Attachment) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can add attachments");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journeyId) {
          {
            j with
            segments = Array.map<Segment, Segment>(
              j.segments,
              func(s) {
                if (s.segmentId == segmentId) {
                  {
                    s with
                    attachments = Array.append(s.attachments, [attachment]);
                  };
                } else {
                  s;
                };
              },
            );
          };
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };

  public query ({ caller }) func getSegmentAttachments(journeyId : Text, segmentId : Text) : async [Attachment] {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can view attachments");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null [];
      case (?existing) existing;
    };
    let journey = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    switch (journey) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?j) {
        let segment = Array.find<Segment>(j.segments, func(s) { s.segmentId == segmentId });
        switch (segment) {
          case null {
            Debug.trap("Segment not found");
          };
          case (?s) {
            return s.attachments;
          };
        };
      };
    };
  };

  // Document extraction and automatic segment generation pipeline
  public shared ({ caller }) func extractAndGenerateSegments(journeyId : Text) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Debug.trap("Unauthorized: Only users can extract and generate segments");
    };
    let userJourneys = switch (principalMap.get(journeys, caller)) {
      case null {
        Debug.trap("Journey not found");
      };
      case (?existing) existing;
    };
    
    // Verify ownership by checking if journey exists in user's list
    let found = Array.find<Journey>(userJourneys, func(j) { j.id == journeyId });
    if (found == null) {
      Debug.trap("Unauthorized: Journey does not belong to caller");
    };
    
    // Simulate extraction and segment generation process
    let updatedJourneys = Array.map<Journey, Journey>(
      userJourneys,
      func(j) {
        if (j.id == journeyId) {
          {
            j with
            extractionPhaseCompleted = true;
            segmentGenerationPhaseCompleted = true;
            updatedAt = Time.now();
          };
        } else {
          j;
        };
      },
    );
    journeys := principalMap.put(journeys, caller, updatedJourneys);
  };
};

