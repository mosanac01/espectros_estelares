% =========================================================================
% SCRIPT: Procesamiento por Lotes de Espectros Estelares (HST)
% =========================================================================
clear; clc;

% 1. Buscamos automáticamente todos los archivos .fits en la carpeta sample_data
archivos = dir('sample_data/*.fits');
num_estrellas = length(archivos);

if num_estrellas == 0
    error('No se han encontrado archivos .fits en la carpeta sample_data.');
end

fprintf('¡Encontrados %d archivos FITS para procesar!\n\n', num_estrellas);

% 2. Preparamos las celdas y vectores para almacenar los resultados del bucle
nombres_archivo = cell(num_estrellas, 1);
nombres_estrellas = cell(num_estrellas, 1); % <--- Nueva celda para el nombre real
valores_z = zeros(num_estrellas, 1);
velocidades = zeros(num_estrellas, 1);
comportamientos = cell(num_estrellas, 1);

% 3. Bucle FOR para recorrer y analizar todas las estrellas de golpe
for i = 1:num_estrellas
    ruta_archivo = fullfile(archivos(i).folder, archivos(i).name);
    fprintf('---------------------------------------------------\n');
    fprintf('Procesando [%d/%d]: %s\n', i, num_estrellas, archivos(i).name);
    
    try
        % Llamamos a la función actualizada (ahora devuelve también el nombre)
        [z, speed, movimiento, nombre_estrella] = analiza_espectro(ruta_archivo);
        
        % Guardamos los resultados en los vectores
        nombres_archivo{i} = archivos(i).name;
        nombres_estrellas{i} = strtrim(nombre_estrella); % Guardamos el nombre oficial limpio
        valores_z(i) = z;
        velocidades(i) = speed;
        comportamientos{i} = movimiento;
        
    catch ME
        % Si ocurre algún error imprevisto con el archivo, lo registramos y seguimos
        fprintf('¡AVISO! Error procesando el archivo %s: %s\n', archivos(i).name, ME.message);
        nombres_archivo{i} = archivos(i).name;
        nombres_estrellas{i} = 'Desconocido';
        valores_z(i) = NaN;
        velocidades(i) = NaN;
        comportamientos{i} = 'Error de procesamiento';
    end
end
fprintf('---------------------------------------------------\n\n');

%% 4. Consolidar resultados en una Tabla de MATLAB
tabla_resultados = table(nombres_archivo, nombres_estrellas, valores_z, velocidades, comportamientos, ...
    'VariableNames', {'Archivo', 'Estrella', 'Redshift_z', 'Velocidad_km_s', 'Comportamiento'});

% Mostramos la tabla final ordenada por consola
disp('===================================================================');
disp('                     TABLA FINAL DE RESULTADOS                     ');
disp('===================================================================');
disp(tabla_resultados);