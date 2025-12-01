import { useInternetIdentity } from './hooks/useInternetIdentity';
import { useGetCallerUserProfile, useSaveCallerUserProfile } from './hooks/useQueries';
import { useState, useEffect } from 'react';
import { ThemeProvider } from 'next-themes';
import { Toaster } from '@/components/ui/sonner';
import Header from './components/Header';
import Footer from './components/Footer';
import ProfileSetup from './components/ProfileSetup';
import Dashboard from './pages/Dashboard';
import { Plane } from 'lucide-react';

export default function App() {
  const { identity, loginStatus } = useInternetIdentity();
  const isAuthenticated = !!identity;
  const { data: userProfile, isLoading: profileLoading, isFetched } = useGetCallerUserProfile();
  const [showWelcome, setShowWelcome] = useState(true);

  const showProfileSetup = isAuthenticated && !profileLoading && isFetched && userProfile === null;
  const showDashboard = isAuthenticated && userProfile !== null;

  useEffect(() => {
    if (isAuthenticated) {
      const timer = setTimeout(() => setShowWelcome(false), 2000);
      return () => clearTimeout(timer);
    }
  }, [isAuthenticated]);

  if (loginStatus === 'initializing') {
    return (
      <ThemeProvider attribute="class" defaultTheme="light" enableSystem>
        <div className="flex min-h-screen items-center justify-center bg-gradient-to-br from-blue-50 via-white to-cyan-50">
          <div className="flex flex-col items-center gap-4">
            <Plane className="h-12 w-12 animate-pulse text-primary" />
            <p className="text-muted-foreground">Loading FlowPilot...</p>
          </div>
        </div>
      </ThemeProvider>
    );
  }

  return (
    <ThemeProvider attribute="class" defaultTheme="light" enableSystem>
      <div className="flex min-h-screen flex-col bg-gradient-to-br from-blue-50 via-white to-cyan-50 dark:from-gray-900 dark:via-gray-800 dark:to-gray-900">
        <Header />
        <main className="flex-1">
          {!isAuthenticated && (
            <div className="container mx-auto flex min-h-[calc(100vh-8rem)] flex-col items-center justify-center px-4 py-12">
              <div className="max-w-md text-center">
                <div className="mb-6 flex justify-center">
                  <div className="rounded-full bg-primary/10 p-6">
                    <Plane className="h-16 w-16 text-primary" />
                  </div>
                </div>
                <h1 className="mb-4 text-4xl font-bold text-foreground">Welcome to FlowPilot</h1>
                <p className="mb-8 text-lg text-muted-foreground">
                  Your intelligent travel companion for seamless trip planning and smart recommendations.
                </p>
                <div className="rounded-lg border bg-card p-6 shadow-sm">
                  <p className="mb-4 text-sm text-muted-foreground">
                    Sign in to start planning your next adventure
                  </p>
                </div>
              </div>
            </div>
          )}
          {showProfileSetup && <ProfileSetup />}
          {showDashboard && userProfile && <Dashboard userName={userProfile.name} />}
        </main>
        <Footer />
        <Toaster />
      </div>
    </ThemeProvider>
  );
}
