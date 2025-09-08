import React, { useEffect, useState } from "react";
import axios from "axios";
import Cookies from "js-cookie";
import SummaryCard from "../molecules/summaryCard";
import { useUser } from "../../context/userContext";

interface Application {
  attributes: {
    status: string;
  };
}

const CompanyHome = () => {
  const { user } = useUser();
  const [applications, setApplications] = useState<Application[]>([]);
  const hostParts = window.location.hostname.split('.');
  let subdomain: string | null = null;

  if (hostParts.length > 2) {
    const sub = hostParts[0];
    if (sub) subdomain = sub; 
  }
  useEffect(() => {
    const fetchData = async () => {
      try {
        const jwtToken = Cookies.get("jwtToken");
        if (!jwtToken) {
          alert("Authorization token missing");
          return;
        }

        const appsRes = await axios.get(`http://${subdomain}.lvh.me:3001/api/v1/applications/get_all`, {
          headers: { Authorization: `${jwtToken}` },
        });

        const allApps: Application[] = appsRes.data.data;
        console.log("App:",allApps)
        const companyApps = allApps.filter(
          (a: any) => a.attributes.company_id === user?.id
        );

        setApplications(companyApps);
        
      } catch (err) {
        console.error("Error fetching company applications:", err);
      }
    };

    if (user?.role === "company") {
      fetchData();
    }
  }, [user]);

  const total = applications.length;
  const pending = applications.filter((a) => a.attributes.status === "pending").length;
  const rejected = applications.filter((a) => a.attributes.status === "rejected").length;
  const hired = applications.filter((a) => a.attributes.status === "hired").length;

  return (
    <div className="container mt-5">
      <SummaryCard total={total} pending={pending} rejected={rejected} hired={hired} />

      {user?.role === "company" ? (
        <div className="text-center my-5">
          <h3 className="fw-bold text-primary">📝 Add Job Now</h3>
          <p className="text-muted">Post a new job and start receiving applications today.</p>
          <a className="btn btn-success px-4 py-2 rounded-3 shadow-sm" onClick={() => {window.location.href = `http://${user?.id}.lvh.me:3000/jobs/new`;}}>
            ➕ Add Job
          </a>
        </div>
      ) : null}
    </div>
  );
};

export default CompanyHome;
