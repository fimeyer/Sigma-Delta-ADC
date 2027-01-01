
scriptDir  = fileparts(mfilename('fullpath'));
projectDir = fileparts(fileparts(scriptDir)); 
resultDir = fullfile(projectDir, 'results');

config = jsondecode(fileread(fullfile(scriptDir, 'config.json')));
set = config.sim.settings; % setting parameters 
sig = config.sim.input; % input signal parameters
c = config.sim.capacitors; % capacitor values for integrator gain factors


% Settings
fb = set.fb; % bandwidth 
fs = set.fs; % sample frequency
vdd = set.vdd; % reference voltage
Vcm = set.vcm; % common mode voltage
vref_high = set.vref_high; % DAC high voltage level
vref_low = set.vref_low; % DAC low voltage level
seed = set.seed; % for randomized noise inputs to generate same noise every time
tstop = config.sim.matlab.tstop;

% Input parameters
fx = sig.f; % frequency of input signal
A = sig.A; % Amplitude of input signal

% gain values
g1 = c.cs1/c.ci1; % gain before first integrator
g2 = c.cs2/c.ci2; % gain before second integrator

models = fieldnames(config.model); % load all model names from the config

% iterate over all models in the config 
for key = 1:numel(models)
    model = config.model.(models{key});

    % skip all models that are not matlab models
    if ~strcmp(model.engine, 'matlab')
        continue
    end

    % delete older models from cache and force reload of the model
    if bdIsLoaded(model.name)
        close_system(model.name, 0)
    end

    load_system(fullfile(projectDir, model.path, model.name + ".slx"))

    out = sim(model.name);
    
    if isequal(out.y1.Time, out.y2.Time, out.v.Time, out.x.Time)
        T = table(out.x.Time, out.x.Data(:), out.y1.Data(:) , out.y2.Data(:) , out.v.Data(:), ...
        'VariableNames', {'time', 'x', 'y1', 'y2', 'v'});

        writetable(T, fullfile(resultDir, ['mat_' model.name '.csv']))
    else
        disp("Error: Time vectors of y and v not equal");
        writetable(0, fullfile(resultDir, ['mat_' model.name '.csv']))
    end

end


