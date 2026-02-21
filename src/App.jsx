import { useState } from 'react'
import { Routes, Route } from 'react-router-dom'
import Bumper from './components/Bumper'
import Navbar from './components/Navbar'
import ProtectedRoute from './components/ProtectedRoute'
import LandingPage from './pages/LandingPage'
import Dashboard from './pages/Dashboard'
import Profile from './pages/Profile'
import Leaderboard from './pages/Leaderboard'
import Courses from './pages/Courses'
import CourseDetail from './pages/CourseDetail'
import LearningInterface from './pages/LearningInterface'
import Community from './pages/CommunityEnhanced'
import Evaluation from './pages/Evaluation'
import AdminDashboard from './pages/AdminDashboard'
import CoachDashboard from './pages/CoachDashboard'
import Auth from './pages/Auth'
import Checkout from './pages/Checkout'
import PaymentSuccess from './pages/PaymentSuccess'
import Billing from './pages/Billing'
import Onboarding from './pages/Onboarding'
import { Events, Scouting, Pricing, Notifications } from './pages/OtherPages'

export default function App() {
  const [showBumper, setShowBumper] = useState(true)

  return (
    <>
      {showBumper && <Bumper onComplete={() => setShowBumper(false)} />}

      {!showBumper && (
        <Routes>
          {/* Public routes */}
          <Route path="/login" element={<Auth />} />
          <Route path="/onboarding" element={<Onboarding />} />
          <Route path="/*" element={
            <>
              <Navbar />
              <Routes>
                {/* Public */}
                <Route path="/" element={<LandingPage />} />
                <Route path="/courses" element={<Courses />} />
                <Route path="/pricing" element={<Pricing />} />

                {/* Protected: any authenticated user */}
                <Route path="/dashboard" element={<ProtectedRoute><Dashboard /></ProtectedRoute>} />
                <Route path="/profile" element={<ProtectedRoute><Profile /></ProtectedRoute>} />
                <Route path="/leaderboard" element={<ProtectedRoute><Leaderboard /></ProtectedRoute>} />
                <Route path="/courses/:courseId" element={<ProtectedRoute><CourseDetail /></ProtectedRoute>} />
                <Route path="/learn/:courseId/:lessonId" element={<ProtectedRoute><LearningInterface /></ProtectedRoute>} />
                <Route path="/community" element={<ProtectedRoute><Community /></ProtectedRoute>} />
                <Route path="/evaluation" element={<ProtectedRoute><Evaluation /></ProtectedRoute>} />
                <Route path="/events" element={<ProtectedRoute><Events /></ProtectedRoute>} />
                <Route path="/scouting" element={<ProtectedRoute><Scouting /></ProtectedRoute>} />
                <Route path="/checkout" element={<ProtectedRoute><Checkout /></ProtectedRoute>} />
                <Route path="/payment-success" element={<ProtectedRoute><PaymentSuccess /></ProtectedRoute>} />
                <Route path="/billing" element={<ProtectedRoute><Billing /></ProtectedRoute>} />
                <Route path="/notifications" element={<ProtectedRoute><Notifications /></ProtectedRoute>} />

                {/* Protected: role-based */}
                <Route path="/coach" element={<ProtectedRoute roles={['coach', 'admin']}><CoachDashboard /></ProtectedRoute>} />
                <Route path="/admin" element={<ProtectedRoute roles={['admin']}><AdminDashboard /></ProtectedRoute>} />
              </Routes>
            </>
          } />
        </Routes>
      )}
    </>
  )
}
