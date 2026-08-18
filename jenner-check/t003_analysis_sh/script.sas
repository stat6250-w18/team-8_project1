*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* Adapted for Jenner from STAT6250-01_w18-team-8_project1_data_preparation.sas
The original file downloads AviationData-edited.xlsx over the wire with
PROC HTTP and PROC IMPORT. This bundle substitutes a small inline sample with
the same column names and types (Event_Id, Location, Injury_Severity,
Aircraft_Category, Make, Model, Purpose_of_Flight, Air_Carrier,
Weather_Condition, Broad_Phase_of_Flight) so the rest of the logic -- the
duplicate check and the analytic-file build -- runs unmodified;

* environmental setup;

* create output formats;
proc format;
    value $WeatherConditionFmt
        'IMC'='Instrument meteorological conditions'
        'UNK'='Unknown'
        'VMC'='Visual meteorological conditions'
    ;
run;

* sample of the raw Aviation dataset, standing in for the wire download in
STAT6250-01_w18-team-8_project1_data_preparation.sas (proc http + proc
import against AviationData-edited.xlsx). Pipe-delimited so free-text
location fields with commas still parse cleanly;
data AviationData_raw;
    length
        Event_Id $14
        Location $25
        Country $20
        Injury_Severity $10
        Aircraft_Category $10
        Make $10
        Model $12
        Purpose_of_Flight $10
        Air_Carrier $25
        Weather_Condition $3
        Broad_Phase_of_Flight $12
    ;
    infile datalines dlm='|' dsd;
    input
        Event_Id $
        Event_Date :mmddyy10.
        Location $
        Country $
        Injury_Severity $
        Aircraft_Category $
        Make $
        Model $
        Purpose_of_Flight $
        Air_Carrier $
        Weather_Condition $
        Broad_Phase_of_Flight $
    ;
    format Event_Date mmddyy10.;
    datalines;
19870101X01|01/01/1987|San Bernardino, CA|United States|Non-Fatal|Airplane|CESSNA|172|Personal|N/A|VMC|LANDING
19870102X02|01/02/1987|Spearfish, SD|United States|Non-Fatal|Airplane|PIPER|PA-32-301T|Personal|N/A|VMC|CRUISE
19870103X03|01/03/1987|Paulding, OH|United States|Incident|Airplane|PIPISTREL|VIRUS SW|Business|N/A|UNK|CRUISE
19870104X04|01/04/1987|Upper Lake, CA|United States|Non-Fatal|Airplane|AEROPRO|EUROFOX|Personal|N/A|VMC|TAKEOFF
19870105X05|01/05/1987|Michigan City, IN|United States|Fatal(2)|Airplane|CESSNA|150L|Personal|N/A|IMC|MANEUVERING
19880106X06|01/06/1988|Santa Ana, CA|United States|Non-Fatal|Airplane|BOEING|737|Business|Southwest Airlines Co|VMC|APPROACH
19880107X07|01/07/1988|Perris, CA|United States|Non-Fatal|Airplane|CESSNA|182|Personal|N/A|VMC|LANDING
19880108X08|01/08/1988|Providenciales, TC|Turks and Caicos|Fatal(5)|Airplane|BEECH|BARON|Business|Delta Air Lines Inc|IMC|TAKEOFF
19880109X09|01/09/1988|Union Mills, NC|United States|Non-Fatal|Airplane|PIPER|PA-28-181|Personal|N/A|VMC|CRUISE
19890110X10|01/10/1989|Bartow, FL|United States|Fatal(1)|Airplane|BELL|206|Business|Delta Air Lines|UNK|LANDING
19890111X11|01/11/1989|Newport, OR|United States|Non-Fatal|Airplane|CESSNA|172|Personal|N/A|VMC|APPROACH
19890112X12|01/12/1989|Groveland, FL|United States|Incident|Airplane|PIPER|PA-32-301T|Personal|N/A|VMC|LANDING
19890113X13|01/13/1989|Los Angeles, CA|United States|Fatal(3)|Airplane|BOEING|737|Business|American Airlines Inc|IMC|CRUISE
19860114X14|01/14/1986|Dallas, TX|United States|Non-Fatal|Airplane|CESSNA|172|Personal|N/A|VMC|TAKEOFF
20170115X15|01/15/2017|Denver, CO|United States|Fatal(4)|Airplane|PIPER|PA-28-181|Personal|N/A|IMC|MANEUVERING
20170116X16|01/16/2017|Atlanta, GA|United States|Non-Fatal|Airplane|BEECH|BARON|Business|Southwest Airlines|VMC|LANDING
20140117X17|01/17/2014|Seattle, WA|United States|Non-Fatal|Airplane|CESSNA|182|Personal|N/A|VMC|CRUISE
20140118X18|01/18/2014|Miami, FL|United States|Fatal(1)|Airplane|BELL|206|Business|American Airlines Inc|UNK|APPROACH
19870119X19|01/19/1987|Phoenix, AZ|United States|Non-Fatal|Airplane|PIPER|PA-32-301T|Personal|N/A|VMC|LANDING
19880120X20|01/20/1988|Chicago, IL|United States|Incident|Airplane|CESSNA|172|Personal|N/A|VMC|TAKEOFF
;
run;

* check raw FRPM dataset for duplicates with respect to its composite key;
proc sort
        nodupkey
        data=AviationData_raw
        dupout=AviationData_raw_dups
        out=_null_
    ;
    by
        Event_Id
    ;
run;

* build analytic dataset from AviationData dataset with the least number of columns and
minimal cleaning/transformation needed to address research questions in
corresponding data-analysis files;
data AviationData_analytic_file;
    retain
        Event_Date
        Location
        Country
        Injury_Severity
        Aircraft_Category
        Make
        Model
        Purpose_of_Flight
        Air_Carrier
        Weather_Condition
        Broad_Phase_of_Flight
    ;
    keep
        Event_Date
        Location
        Country
        Injury_Severity
        Aircraft_Category
        Make
        Model
        Purpose_of_Flight
        Air_Carrier
        Weather_Condition
        Broad_Phase_of_Flight
    ;
    set AviationData_raw;
run;


*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* Adapted for Jenner from
STAT6250-01_w18-team-8_project1_data_analysis_by_SH.sas

This file uses the following analytic dataset to address three research
questions regarding civil aviation accidents from 1962 to 2017.

Dataset Name: AviationData_analytic_file created in external file
STAT6250-01_w18-team-8_project1_data_preparation.sas, which is assumed to be
in the same directory as this file.

Jenner adaptation note: the original file loads the analytic dataset by
%include-ing STAT6250-01_w18-team-8_project1_data_preparation.sas after an
OS-level cd trick to resolve the relative path. Both are environment-specific,
so this bundle inlines that file's data-prep logic (with a small synthetic
sample standing in for the wire-downloaded AviationData-edited.xlsx) directly
above, unmodified below;

title1
'Research Question: What are the top five makes of planes that had the most accidents?'
;

title2
'Rationale: This should help identify whether or not there is a particular make of plane that is more prone to accidents.'
;

*
Methodology: Use PROC FREQ to generate a frequency table based on the dataset
that counts the accidents by Make. Then, use PROC SORT to sort the data by
descending count, in order to find the top five makes of planes to have an
accident. Finally, use PROC PRINT of the first nine observations, this is due
to the inconsistency in the values of the Make column.
;

proc freq
       data = AviationData_analytic_file
   ;
   table
       Make / out = FreqCount list
   ;
run;

proc sort
       data = FreqCount
       out = FreqCount_Desc
   ;
   by
       descending count
   ;
run;

proc print
       data = FreqCount_Desc(obs=9)
   ;
run;
title;
footnote;



title1
'Research Question: What is the distribution of accidents during each phase of flight?'
;

title2
'Rationale: This will help determine if there is a phase of flight that may be more prone to error or danger that results in an accident.'
;

*
Methodology: Use PROC FREQ to generate a frequency table based on the dataset
that counts the accidents by Broad Phase of Flight. Then, use PROC SORT to
sort the data by descending percent.
;

proc freq
       data = AviationData_analytic_file
   ;
   table
       Broad_Phase_of_Flight / out = FreqCount list
   ;
run;

proc sort
       data = FreqCount
       out = FreqCount_Desc
   ;
   by
       descending percent
   ;
run;

proc print
        data = FreqCount_Desc
   ;
run;
title;
footnote;



title1
'Research Question: What are the top three years that had the greatest amount of accidents and the top three years that had the least amount of accidents?'
;

title2
'Rationale: This will help determine if aviation safety is getting any better.'
;

*
Methodology: Use PROQ FREQ to generate a dataset that counts the accidents by
year, and then use PROC SORT to sort the data by descending count.
;

proc freq
       data = AviationData_analytic_file
   ;
   table
       Event_Date / out = FreqCount list
   ;
   format
       Event_Date year4.
    ;
run;

proc sort
       data = FreqCount
       out = FreqCount_Desc
   ;
   by
       descending count
   ;
run;

proc print
        data = FreqCount_Desc
    ;
run;
title;
footnote;
