% =========================================================================
% PROYECTO: Análisis de Espectros Estelares 
% Datos: Espectro FITS de HUBBLE
% =========================================================================

%% 1. Cargar y preparar los datos

archivo = 'sample_data/obc407040_sx1.fits';
%archivo = 'sample_data/o6ih50060_sx1.fits';

% Leemos TODA la primera tabla binaria. 
% MATLAB lo guarda como una lista de celdas (Cell Array)
% fitsread sirve para leer archivos .FITS
datos_tabla = fitsread(archivo, 'bintable', 1);

% Extraemos los datos usando el orden del script exploratorio:
% {3} es WAVELENGTH y {7} es FLUX
% Usamos double() y (:) para asegurar que sean vectores verticales numéricos
lambda = double(datos_tabla{3}(:));
flujo = double(datos_tabla{7}(:));


%% 2. Visualización inicial del espectro
figure;
plot(lambda, flujo, 'k-', 'LineWidth', 0.8);
xlabel('Longitud de onda (Angstroms)');
ylabel('Intensidad (Flujo)');
title('Espectro Estelar (Datos Brutos Hubble)');
grid on;


%% 3. Encontrar la línea del Hidrógeno-Alfa (Ha)
% Valor teórico de la línea Ha en el laboratorio (en Angstroms)
lambda_reposo = 6562.8; 

% Creamos una ventana lógica para buscar solo alrededor de ese valor
% (entre 6500 y 6650 Angstroms para tener margen si la estrella se mueve rápido)
ventana = lambda > 6500 & lambda < 6650;

% --- CONTROL DE ERRORES ---
% Si la ventana está vacía (no hay datos en ese rango)
if sum(ventana) == 0
    fprintf('\n¡ALERTA!\n');
    fprintf('El espectro capturado va de %.1f a %.1f Angstroms.\n', min(lambda), max(lambda));
    fprintf('No contiene la línea del Hidrógeno (6562.8 Å). Imposible calcular velocidad.\n');
    return; % Esto detiene el script aquí mismo para que no dé errores raros
end
% --------------------------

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

% Calculamos z (desplazamiento al rojo) usando el valor de reposo en Angstroms (6562.8)
z = (lambdaHa / lambda_reposo) - 1;

% Calculamos la velocidad radial de la estrella
speed = z * c;

% Mostramos los resultados por consola
fprintf('\n--- RESULTADOS ---\n');
fprintf('Factor de desplazamiento al rojo (z): %f\n', z);
fprintf('Velocidad de la estrella: %.2f km/s\n', speed);

% Conclusión:
if speed > 0
    fprintf('Conclusión: La estrella se está ALEJANDO de la Tierra (Redshift).\n');
else
    fprintf('Conclusión: La estrella se está ACERCANDO a la Tierra (Blueshift).\n');
end