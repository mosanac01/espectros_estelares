% 1. Definir la ruta del archivo
archivo = 'sample_data/spec_HD_94028.fits';

% 2. Leer la estructura del archivo FITS
info = fitsinfo(archivo);

% 3. Mostrar las partes que contiene el archivo
disp('--- CONTENIDO DEL ARCHIVO FITS ---');
if isfield(info, 'BinaryTable')
    fprintf('Tablas binarias encontradas: %d\n', length(info.BinaryTable));
    
    % 4. Extraer los nombres de las columnas de la primera tabla
    disp('--- COLUMNAS DE LA TABLA ---');
    columnas = info.BinaryTable(1).Keywords;
    
    nombres_columnas = {};
    for i = 1:size(columnas, 1)
        if startsWith(columnas{i,1}, 'TTYPE')
            nombres_columnas{end+1} = columnas{i,2};
        end
    end
    disp(nombres_columnas');
else
    disp('No se ha encontrado ninguna tabla binaria. El archivo podría tener otra estructura.');
end