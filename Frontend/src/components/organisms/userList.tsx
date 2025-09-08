import React, { useEffect, useState } from "react";
import axios from "axios";
import Cookies from "js-cookie";

interface User {
  id: string;
  attributes: {
    id: number;
    email: string;
    name: string | null;
    role: string;
  };
}

const UserList = () => {
  const [users, setUsers] = useState<User[]>([]);

  useEffect(() => {
    const fetchUsers = async () => {
      try {
        const jwtToken = Cookies.get("jwtToken");
        if (!jwtToken) {
          alert("Authorization token missing");
          return;
        }

        const res = await axios.get("http://admin.lvh.me:3001/api/v1/users/get_all", {
          headers: { Authorization: `${jwtToken}` },
        });
        setUsers(res.data.data);
      } catch (err) {
        console.error("Error fetching users:", err);
      }
    };

    fetchUsers();
  }, []);

  const handleDelete = async (id: string) => {
    try {
      const jwtToken = Cookies.get("jwtToken");
      if (!jwtToken) {
        alert("Authorization token missing");
        return;
      }

      await axios.delete(`http://admin.lvh.me:3001/api/v1/users/${id}`, {
        headers: { Authorization: `${jwtToken}` },
      });

      setUsers(users.filter((user) => user.id !== id));
    } catch (err) {
      console.error("Error deleting user:", err);
      alert("Failed to delete user");
    }
  };

  return (
    <div className="container mt-5">
      <h3 className="fw-bold text-primary mb-4">User List</h3>
      <div className="row">
        {users.map((user) => (
          <div key={user.id} className="col-md-6 col-lg-4 mb-3">
            <div className="card shadow-sm">
              <div className="card-body">
                <h5 className="card-title">{user.attributes.name || "No Name"}</h5>
                <p className="card-text">
                  <strong>Email:</strong> {user.attributes.email}
                  <br />
                  <strong>Role:</strong> {user.attributes.role}
                </p>
                
                <button
                  className="btn btn-danger btn-sm"
                  onClick={() => handleDelete(user.id)}
                  disabled={user.attributes.role === "admin"}
                >
                  Delete
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default UserList;
