import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useActor } from './useActor';
import type { UserProfile, Journey, UserPreferences, ChecklistItem, PackingChecklistItem, Attachment } from '../backend';

// User Profile Queries
export function useGetCallerUserProfile() {
  const { actor, isFetching: actorFetching } = useActor();

  const query = useQuery<UserProfile | null>({
    queryKey: ['currentUserProfile'],
    queryFn: async () => {
      if (!actor) throw new Error('Actor not available');
      return actor.getCallerUserProfile();
    },
    enabled: !!actor && !actorFetching,
    retry: false,
  });

  return {
    ...query,
    isLoading: actorFetching || query.isLoading,
    isFetched: !!actor && query.isFetched,
  };
}

export function useSaveCallerUserProfile() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (profile: UserProfile) => {
      if (!actor) throw new Error('Actor not available');
      return actor.saveCallerUserProfile(profile);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['currentUserProfile'] });
    },
  });
}

// Journey Queries
export function useGetJourneys() {
  const { actor, isFetching } = useActor();

  return useQuery<Journey[]>({
    queryKey: ['journeys'],
    queryFn: async () => {
      if (!actor) return [];
      return actor.getJourneys();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useGetJourney(journeyId: string | null) {
  const { actor, isFetching } = useActor();

  return useQuery<Journey | null>({
    queryKey: ['journey', journeyId],
    queryFn: async () => {
      if (!actor || !journeyId) return null;
      return actor.getJourney(journeyId);
    },
    enabled: !!actor && !isFetching && !!journeyId,
  });
}

export function useSaveJourney() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (journey: Journey) => {
      if (!actor) throw new Error('Actor not available');
      return actor.saveJourney(journey);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
    },
  });
}

export function useUpdateJourney() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (journey: Journey) => {
      if (!actor) throw new Error('Actor not available');
      return actor.updateJourney(journey);
    },
    onSuccess: (_, variables) => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
      queryClient.invalidateQueries({ queryKey: ['journey', variables.id] });
    },
  });
}

export function useDeleteJourney() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (journeyId: string) => {
      if (!actor) throw new Error('Actor not available');
      return actor.deleteJourney(journeyId);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
    },
  });
}

export function useStartTrip() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (journeyId: string) => {
      if (!actor) throw new Error('Actor not available');
      return actor.startTrip(journeyId);
    },
    onSuccess: (_, journeyId) => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
      queryClient.invalidateQueries({ queryKey: ['journey', journeyId] });
    },
  });
}

// Upload Phase Queries
export function useCompleteUploadPhase() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (journeyId: string) => {
      if (!actor) throw new Error('Actor not available');
      return actor.completeUploadPhase(journeyId);
    },
    onSuccess: (_, journeyId) => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
      queryClient.invalidateQueries({ queryKey: ['journey', journeyId] });
    },
  });
}

export function useIsUploadPhaseCompleted(journeyId: string | null) {
  const { actor, isFetching } = useActor();

  return useQuery<boolean>({
    queryKey: ['uploadPhaseCompleted', journeyId],
    queryFn: async () => {
      if (!actor || !journeyId) return false;
      return actor.isUploadPhaseCompleted(journeyId);
    },
    enabled: !!actor && !isFetching && !!journeyId,
  });
}

// Extraction and Segment Generation Queries
export function useExtractAndGenerateSegments() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (journeyId: string) => {
      if (!actor) throw new Error('Actor not available');
      return actor.extractAndGenerateSegments(journeyId);
    },
    onSuccess: (_, journeyId) => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
      queryClient.invalidateQueries({ queryKey: ['journey', journeyId] });
      queryClient.invalidateQueries({ queryKey: ['extractionPhaseCompleted', journeyId] });
      queryClient.invalidateQueries({ queryKey: ['segmentGenerationPhaseCompleted', journeyId] });
    },
  });
}

export function useIsExtractionPhaseCompleted(journeyId: string | null) {
  const { actor, isFetching } = useActor();

  return useQuery<boolean>({
    queryKey: ['extractionPhaseCompleted', journeyId],
    queryFn: async () => {
      if (!actor || !journeyId) return false;
      return actor.isExtractionPhaseCompleted(journeyId);
    },
    enabled: !!actor && !isFetching && !!journeyId,
  });
}

export function useIsSegmentGenerationPhaseCompleted(journeyId: string | null) {
  const { actor, isFetching } = useActor();

  return useQuery<boolean>({
    queryKey: ['segmentGenerationPhaseCompleted', journeyId],
    queryFn: async () => {
      if (!actor || !journeyId) return false;
      return actor.isSegmentGenerationPhaseCompleted(journeyId);
    },
    enabled: !!actor && !isFetching && !!journeyId,
  });
}

// Attachment Queries
export function useGetSegmentAttachments(journeyId: string | null, segmentId: string | null) {
  const { actor, isFetching } = useActor();

  return useQuery<Attachment[]>({
    queryKey: ['segmentAttachments', journeyId, segmentId],
    queryFn: async () => {
      if (!actor || !journeyId || !segmentId) return [];
      return actor.getSegmentAttachments(journeyId, segmentId);
    },
    enabled: !!actor && !isFetching && !!journeyId && !!segmentId,
  });
}

export function useAddSegmentAttachment() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({ journeyId, segmentId, attachment }: { journeyId: string; segmentId: string; attachment: Attachment }) => {
      if (!actor) throw new Error('Actor not available');
      return actor.addSegmentAttachment(journeyId, segmentId, attachment);
    },
    onSuccess: (_, variables) => {
      queryClient.invalidateQueries({ queryKey: ['journeys'] });
      queryClient.invalidateQueries({ queryKey: ['journey', variables.journeyId] });
      queryClient.invalidateQueries({ queryKey: ['segmentAttachments', variables.journeyId, variables.segmentId] });
    },
  });
}

// Checklist Queries
export function useGetPreparationChecklist() {
  const { actor, isFetching } = useActor();

  return useQuery<ChecklistItem[]>({
    queryKey: ['preparationChecklist'],
    queryFn: async () => {
      if (!actor) return [];
      return actor.getPreparationChecklist();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useSavePreparationChecklist() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (items: ChecklistItem[]) => {
      if (!actor) throw new Error('Actor not available');
      return actor.savePreparationChecklist(items);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['preparationChecklist'] });
    },
  });
}

export function useGetPackingChecklist() {
  const { actor, isFetching } = useActor();

  return useQuery<PackingChecklistItem[]>({
    queryKey: ['packingChecklist'],
    queryFn: async () => {
      if (!actor) return [];
      return actor.getPackingChecklist();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useSavePackingChecklist() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (items: PackingChecklistItem[]) => {
      if (!actor) throw new Error('Actor not available');
      return actor.savePackingChecklist(items);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['packingChecklist'] });
    },
  });
}

// Preferences Queries
export function useGetPreferences() {
  const { actor, isFetching } = useActor();

  return useQuery<UserPreferences | null>({
    queryKey: ['preferences'],
    queryFn: async () => {
      if (!actor) return null;
      return actor.getPreferences();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useSavePreferences() {
  const { actor } = useActor();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (prefs: UserPreferences) => {
      if (!actor) throw new Error('Actor not available');
      return actor.savePreferences(prefs);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['preferences'] });
    },
  });
}

