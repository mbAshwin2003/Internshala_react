import './App.css'
import React from "react";
import Navbar from "./components/Navbar/navbar";

const App = () => {
  return (
    <BrowserRouter>
      <Navbar />
      <Routes>
        {/* Add your routes here */}
      </Routes>
    </BrowserRouter>
  );
};

export default App;


