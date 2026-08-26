function [z, speed, movimiento, nombre_estrella] = analiza_espectro(archivo_fits)
    % analizar_espectro Lee un FITS de HUBBLE, dibuja su espectro, encuentra 
    % la línea de Hidrógeno-Alfa y calcula su velocidad radial.
    %
    % USO: [z, speed] = analizar_espectro('ruta/al/archivo.fits')

    % Si el usuario olvidó poner '.fits' al final, se lo añadimos automáticamente
    if ~endsWith(archivo_fits, '.fits')
        archivo_fits = [archivo_fits, '.fits'];
    end

    %% 1. Leer metadatos para obtener el nombre de la estrella
    info = fitsinfo(archivo_fits);
    claves = info.PrimaryData.Keywords;
    
    % Buscamos TARGNAME (Target Name) usado por el Hubble
    idx_nombre = find(strcmp(claves(:,1), 'TARGNAME'));
    if ~isempty(idx_nombre)
        nombre_estrella = claves{idx_nombre(1), 2}; 
    else
        nombre_estrella = 'Desconocida'; 
    end


    %% 2. Cargar y preparar los datos (Formato Hubble)
    datos_tabla = fitsread(archivo_fits, 'bintable', 1);
    
    % {3} es WAVELENGTH y {7} es FLUX
    lambda = double(datos_tabla{3}(:));
    flujo = double(datos_tabla{7}(:));



    %% 3. Encontrar la línea del Hidrógeno-Alfa (Ha)
    lambda_reposo = 6562.8; 
    ventana = lambda > 6500 & lambda < 6650;
    
    % --- CONTROL DE ERRORES ---
    if sum(ventana) == 0
        fprintf('\n¡ALERTA PARA: %s!\n', strtrim(nombre_estrella));
        fprintf('El espectro capturado va de %.1f a %.1f Angstroms.\n', min(lambda), max(lambda));
        fprintf('No contiene la línea del Hidrógeno. Omitiendo cálculos...\n');
        
        % Asignamos NaN (Not a Number) para que la función no dé error al salir
        z = NaN; 
        speed = NaN;
        movimiento = NaN;
        return; 
    end
    % --------------------------
    
    % Filtramos nuestros vectores para quedarnos solo con ese trocito
    lambda_ventana = lambda(ventana);
    flujo_ventana = flujo(ventana);
    
    % Buscamos el punto mínimo SOLO en esa ventana y obtenemos long. onda
    [flujoHa, idx_local] = min(flujo_ventana);
    lambdaHa = lambda_ventana(idx_local);

    fprintf('Longitud de onda teórica H-alpha: %.2f Å\n', lambda_reposo);
    fprintf('Longitud de onda observada H-alpha: %.2f Å\n', lambdaHa);


    %% 4. Calcular el desplazamiento al rojo (z) y la velocidad
    c = 299792.458; 
    z = (lambdaHa / lambda_reposo) - 1;
    speed = z * c;


    %% 5. Visualización de la gráfica y Guardado en Disco
    % Creamos una carpeta para guardar las imágenes si no existe
    if ~exist('graficas_generadas', 'dir')
        mkdir('graficas_generadas');
    end

    % Hacemos la ventana más ancha para que quepan dos gráficas bien
    figure('Position', [100, 100, 1000, 400]); 
    
    % --- PANEL IZQUIERDO: Espectro Completo ---
    subplot(1, 2, 1); % (1 fila, 2 columnas, posición 1)
    plot(lambda, flujo, 'k-', 'LineWidth', 0.8);
    hold on;
    plot(lambdaHa, flujoHa, 'rs', 'MarkerSize', 10, 'LineWidth', 2);
    
    title(['Espectro Completo: ', strrep(nombre_estrella, '_', '\_')]);
    xlabel('Longitud de onda (Angstroms)');
    ylabel('Intensidad (Flujo)');
    grid on;
    hold off;

    % --- PANEL DERECHO: Zoom en la línea H-Alfa ---
    subplot(1, 2, 2); % (1 fila, 2 columnas, posición 2)
    plot(lambda, flujo, 'k-', 'LineWidth', 1.2); % Línea un poco más gruesa
    hold on;
    plot(lambdaHa, flujoHa, 'rs', 'MarkerSize', 12, 'LineWidth', 2);
    
    % Hacemos el "zoom" limitando el eje X a +/- 30 Angstroms alrededor del valle
    margen_zoom = 100; 
    xlim([lambdaHa - margen_zoom, lambdaHa + margen_zoom]);
    
    title('Detalle ampliado (Zoom en H-Alfa)');
    xlabel('Longitud de onda (Angstroms)');
    ylabel('Intensidad (Flujo)');
    grid on;
    hold off;

    % Guardar la figura automáticamente como PNG
    [~, nombre_limpio, ~] = fileparts(archivo_fits);
    nombre_imagen = fullfile('graficas_generadas', [nombre_limpio, '_analisis.png']);
    saveas(gcf, nombre_imagen);


    %% 6. Definir el movimiento y mostrar resultados
    if speed > 0
        movimiento = 'Alejandose (Redshift)';
    else
        movimiento = 'Acercandose (Blueshift)';
    end

    fprintf('\n--- RESULTADOS PARA: %s ---\n', strtrim(nombre_estrella));
    fprintf('Factor de desplazamiento al rojo (z): %f\n', z);
    fprintf('Velocidad de la estrella: %.2f km/s\n', speed);
    fprintf('Conclusión: Se está %s.\n', movimiento);

end