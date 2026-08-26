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


%% 3. Encontrar la línea del Hidrógeno-Alfa (Ha)
% Valor teórico de la línea Ha en el laboratorio (en Angstroms)
lambda_reposo = 6562.8; 

% Creamos una ventana lógica para buscar solo alrededor de ese valor
% (entre 6500 y 6650 Angstroms para tener margen si la estrella se mueve rápido)
ventana = lambda > 6500 & lambda < 6650;

% Filtramos nuestros vectores para quedarnos solo con ese trocito
lambda_ventana = lambda(ventana);
flujo_ventana = flujo(ventana);

% Buscamos el punto mínimo SOLO en esa ventana
[flujoHa, idx_local] = min(flujo_ventana);

% Obtenemos la longitud de onda exacta donde ocurre esa caída
lambdaHa = lambda_ventana(idx_local);

fprintf('Longitud de onda teórica H-alpha: %.2f Å\n', lambda_reposo);
fprintf('Longitud de onda observada H-alpha: %.2f Å\n', lambdaHa);

%% 4. Marcar el punto en la gráfica
hold on;
plot(lambdaHa, flujoHa, 'rs', 'MarkerSize', 10, LineWidth=2);
hold off;


%% 5. Calcular el desplazamiento al rojo (z) y la velocidad
% Velocidad de la luz en km/s
c = 299792.458; 

% Calculamos z (desplazamiento al rojo) usando el 
% valor de reposo en Angstroms (6562.8)
z = (lambdaHa / lambda_reposo) - 1;

% Calculamos la velocidad radial de la estrella
speed = z * c;

% Mostramos los resultados por consola
fprintf('\n--- RESULTADOS ASTROFÍSICOS ---\n');
fprintf('Factor de desplazamiento al rojo (z): %f\n', z);
fprintf('Velocidad de la estrella: %.2f km/s\n', speed);

% Conclusión:
if speed > 0
    fprintf('Conclusión: La estrella se está ALEJANDO de la Tierra (Redshift).\n');
else
    fprintf('Conclusión: La estrella se está ACERCANDO a la Tierra (Blueshift).\n');
end