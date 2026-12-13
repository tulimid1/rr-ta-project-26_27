%% API call
clear; clc; close('all');

NCT_NUMBER = "NCT03131960";
CLINICAL_TRIALS_URL = "https://clinicaltrials.gov/api/v2/studies/";
studyURL = CLINICAL_TRIALS_URL + NCT_NUMBER;

apiOptions = weboptions('ContentType', 'json', 'Timeout', 30);
data = webread(studyURL, apiOptions);


%% Data organization

outcomeMeasures = data.resultsSection.outcomeMeasuresModule.outcomeMeasures;
outcomeMeasure = outcomeMeasures{1};

measurements = outcomeMeasure.classes(1).categories(1).measurements;

groupNames = {outcomeMeasure.groups.title};
measurements(1).groupName = groupNames{1};
measurements(2).groupName = groupNames{2};

armLabels = strings(nMeasurements, 1);
values      = nan(nMeasurements, 1);
errorLow    = nan(nMeasurements, 1);
errorHigh   = nan(nMeasurements, 1);

for iMeasurement = 1:nMeasurements
    measurement = measurements(iMeasurement);
    measurementIdx = find(groupIds == string(measurement.groupId), 1);

    armLabels(iMeasurement) = groupNames(measurementIdx);

    values(iMeasurement) = str2double(measurement.value);

    errorLow(iMeasurement)  = str2double(measurement.spread);
    errorHigh(iMeasurement) = errorLow(iMeasurement);
    
end

%% Visualize

figure();
x = categorical(armLabels, armLabels); 
bar(x, values);
hold('on');
errorbar(x, values, errorLow, errorHigh, "k", ...
    "LineStyle", "none", "LineWidth", 1.5);
ylabel('Change');
title(outcomeMeasure.title);
