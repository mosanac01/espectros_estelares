function [z, speed] = analiza_espectro(archivo_fits)
    % analizar_espectro Lee un FITS de SDSS, dibuja su espectro, encuentra 
    % la línea de Hidrógeno-Alfa y calcula su velocidad radial.
    %
    % USO: [z, speed] = analizar_espectro('ruta/al/archivo.fits')

    % Si el usuario olvidó poner '.fits' al final, se lo añadimos automáticamente
    if ~endsWith(archivo_fits, '.fits')
        archivo_fits = [archivo_fits, '.fits'];
    end

    %% 1. Cargar y preparar los datos
    datos_tabla = fitsread(archivo_fits, 'bintable', 1);
    flujo = datos_tabla{1};
    log_lambda = datos_tabla{2};
    lambda = 10 .^ log_lambda;

    %% 2. Encontrar la línea del Hidrógeno-Alfa (Ha)
    lambda_reposo = 6562.8; 
    ventana = lambda > 6500 & lambda < 6650;
    
    lambda_ventana = lambda(ventana);
    flujo_ventana = flujo(ventana);
    
    [flujoHa, idx_local] = min(flujo_ventana);
    lambdaHa = lambda_ventana(idx_local);

    %% 3. Calcular el desplazamiento al rojo (z) y la velocidad
    c = 299792.458; 
    z = (lambdaHa / lambda_reposo) - 1;
    speed = z * c;

    %% 4. Visualización de la gráfica
    figure;
    plot(lambda, flujo, 'k-', 'LineWidth', 0.8);
    hold on;
    plot(lambdaHa, flujoHa, 'rs', 'MarkerSize', 10, LineWidth=2);
    
    title('Espectro de la estrella');
    xlabel('Longitud de onda (Angstroms)');
    ylabel('Intensidad (Flujo)');
    grid on;
    hold off;

    %% 6. Mostrar resultados por consola
    fprintf('\n--- RESULTADOS: ---\n');
    fprintf('Factor de desplazamiento al rojo (z): %f\n', z);
    fprintf('Velocidad de la estrella: %.2f km/s\n', speed);
    
    if speed > 0
        fprintf('Conclusión: Se está ALEJANDO de nosotros.\n');
    else
        fprintf('Conclusión: Se está ACERCANDO a nosotros.\n');
    end
end