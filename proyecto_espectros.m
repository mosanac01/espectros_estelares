% =========================================================================
% PROYECTO: Análisis de Espectros Estelares 
% Datos: Espectro FITS de SDSS
% =========================================================================

%% 1. Cargar y preparar los datos
archivo = 'sample_data/spec_HD_94028.fits';

% Leemos TODA la primera tabla binaria. 
% MATLAB lo guarda como una lista de celdas (Cell Array)
% fitsread sirve para leer archivos .FITS
datos_tabla = fitsread(archivo, 'bintable', 1);

% Extraemos los datos usando el orden que descubrimos antes:
% {1} es flux, {2} es loglam
flujo = datos_tabla{1};
log_lambda = datos_tabla{2};

% La NASA/SDSS guarda el logaritmo en base 10. Lo deshacemos para tener Angstroms.
lambda = 10 .^ log_lambda; 

%% 2. Visualización inicial del espectro
figure;
plot(lambda, flujo, 'k-', 'LineWidth', 0.8);
xlabel('Longitud de onda (Angstroms)');
ylabel('Intensidad (Flujo)');
title('Espectro Estelar (Datos Brutos SDSS)');
grid on;