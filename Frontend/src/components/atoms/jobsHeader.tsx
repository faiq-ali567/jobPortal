import React, {useState} from 'react';
import { makeStyles } from "tss-react/mui";



const useStyles = makeStyles()(() => ({
    topDivHeader:{
        minHeight: "200px",
    },
    bottomDivHeader : {
        minHeight: "100%",
        width: "33%"
    }
}));

interface headerProps{
    text : string;
}

const JobsHeader = ({text} : headerProps) => {
    const {classes} = useStyles();
    return (
        <div className={`container-fluid bg-black d-flex justify-content-center ${classes.topDivHeader}`} >
            <div className={`d-flex justify-content-center align-items-center ${classes.bottomDivHeader}`}>
                <p className="fs-1 fw-bold text-white text-center">
                    {text}
                </p>
            </div>
        </div>
    );
}







export default JobsHeader;