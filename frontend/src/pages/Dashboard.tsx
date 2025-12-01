import { useState } from 'react';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import ItineraryList from '../components/ItineraryList';
import CreateItinerary from '../components/CreateItinerary';
import LiveTripView from '../components/LiveTripView';
import { MapPin, Plus, Plane } from 'lucide-react';
import { Button } from '@/components/ui/button';

interface DashboardProps {
  userName: string;
}

export default function Dashboard({ userName }: DashboardProps) {
  const [showCreateItinerary, setShowCreateItinerary] = useState(false);

  return (
    <div className="container mx-auto px-4 py-6">
      <div className="mb-6">
        <h1 className="text-2xl font-bold text-foreground">Hello, {userName}! ✈️</h1>
        <p className="text-muted-foreground">Plan your trips and manage your journeys</p>
      </div>

      <Tabs defaultValue="trips" className="w-full">
        <TabsList className="grid w-full grid-cols-2">
          <TabsTrigger value="trips" className="gap-2">
            <MapPin className="h-4 w-4" />
            My Trips
          </TabsTrigger>
          <TabsTrigger value="live" className="gap-2">
            <Plane className="h-4 w-4" />
            Live Trip
          </TabsTrigger>
        </TabsList>

        <TabsContent value="trips" className="mt-6 space-y-4">
          <div className="flex justify-center sm:justify-end">
            <Button onClick={() => setShowCreateItinerary(true)} className="gap-2" size="lg">
              <Plus className="h-5 w-5" />
              Create Trip
            </Button>
          </div>
          <ItineraryList />
          {showCreateItinerary && <CreateItinerary onClose={() => setShowCreateItinerary(false)} />}
        </TabsContent>

        <TabsContent value="live" className="mt-6">
          <LiveTripView />
        </TabsContent>
      </Tabs>
    </div>
  );
}
