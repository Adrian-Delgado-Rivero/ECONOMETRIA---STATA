////////////////////////////////////////////////////////////////////////////////
//	PROYECTO: MINCER APLIADOS POR CUANTILES 	
//	AUTOR: ADRIAN ALEJANDRO DELGADO RIVERO
//	BASE DE DATOS: FORO REGIONAL 2024.SAV
//	FUENTE: CERES
//	VARIABLES: 
//		
////////////////////////////////////////////////////////////////////////////////
///////////////////// PREVIO /////////////////////////////////	


*1.cambiamos directorio de trabajo (carpeta de guardado)
cd "C:\Users\Usuario\Documents\INVESTIGACIONES\CERES2025"
*2.Importamos la base de datos 
import spss "C:\Users\Usuario\Documents\CERES\BD FR CERES\BD FR 2024.sav",clear 
*3. Seleccionamos las variables

keep Edad /// edad
	Sexo /// sexo
	ESTRATO /// departamento
	OCUP4A /// condicion_ocupacional
	OCUP1A /// grupo_ocupacional
	SOCT2 /// perspectiva_actual
	SOCT2P /// perspectiva_futura
	IDIO2P /// perspectiva_personal_futura
	ED /// eduacion
	NIVED /// niv edu
	PVE /// pve
	NETID /// Autoidentificacion etinica
	RB9 /// de acuerdo con la democracia?
	Q10NEW /// ingresos
	Municipio // municipios
	

*RENOMBRAR

	ren	Edad			edad
	ren	Sexo			sexo
	ren	ESTRATO			depto
	ren	OCUP4A			cond_oc
	ren	OCUP1A			gr_oc
	ren	SOCT2			PE_actual
	ren	SOCT2P			PE_futura
	ren	IDIO2P			PEP_futura
	ren	ED				edu
	ren	Municipio		Municipio
	ren NIVED			niv_edu

*4. Seleccionamos los casos

drop if NETID == 98
drop if NETID == 88
drop if RB9 == 98
drop if RB9 == 88	 
	 
///////////////////// CREACION DE VARIABLES //////////////////////////
*5. Creamos las variables  necesarias para realizar el modelo Mincer	 
generate ingreso = .
local valores 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16
local montos 0 300 750 1000 1200 1400 1650 1950 2200 2450 2800 3150 3500 4050 5100 6650 8000

forvalues i = 1/17 {
    replace ingreso = `:word `i' of `montos'' if Q10NEW == `:word `i' of `valores''
}

*Nota: En el caso de la Encuesta del foro regional 2024, la variable de ingresos es dada en rangos, por lo cual se recodifica en una nueva, tomando como valor el valor medio entre los rangos y 8000 para el extremo superior

generate escolaridad = .
local valores 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19
local montos  0 1 2 3 4 5 6 7 8  9 10 11 12 13 14 15 16 17 18

forvalues i = 1/19 {
    replace escolaridad = `:word `i' of `montos'' if edu == `:word `i' of `valores''
}

*Nota: En el caso de la Encuesta del foro regional 2024, la variable de eduacion toma los valores de 1 a 19, y las etiquetas indican que el valor 1 es igual a no tener educacion,  por lo cual para un analisis correcto es necesario  recodificar la variable


generate exper = ((edad-6)-escolaridad) //  experiencia
replace exper=0 if edad<0 // remplazamos experiencia nula si no tienen edad registrada
generate exper2 = exper*exper

///////////////////// MINCER /////////////////////////////////	

*6. Realizamos el MCO sin variables ampliadas, a modo de control

reg  ingreso escolaridad exper exper2 // simple
estimates store MCO1  // Guarda resultados bajo el nombre "MCO1"

*7. Realizamos el MCO con variables ampliadas

reg  ingreso escolaridad exper exper2 i.NETID i.RB9 i.PE_actual // extendido
estimates store MCO2  // Guarda resultados bajo el nombre "MCO1"

*8. Realizamos el modelo de regresion cuantilica respecto a los cuantiles de interes con las variables ampliadas
foreach q in 10 25 50 75 90 {
    qreg ingreso escolaridad exper exper2 i.NETID i.RB9 i.PE_actual, quantile(0.`q') 
    estimates store Q`q'
}

*NOTA: Usamos el bucle para usar qreg y no sqreg, porque esta ultima no permite guardar las estimaciones

///////////////////// TABLA ESTAMACIONES  /////////////////////////////////	

*9. Observamos la comparativa de los modelos en funcion de las estimaciones de interes.

estimates table MCO1 MCO2 Q10 Q25 Q50 Q75 Q90 , ///
    b(%7.2f)  /// Coeficientes Con 2 decimales
	star(0.01 0.05 0.1)  /// Muestra estrellas para significancia (1%, 5%, 10%)
    stats(N r2 r2_p) /// Numero de casos, r2 y pseudo r2
    title("Comparación: MCO vs. Regresión Cuantílica")

*10. Exportacion a excel
	
	
* Instalar estout si no está instalado 
*capture ssc install estout, replace // para organizar los resultados econometricos en tablas en su momento de exportacion

esttab MCO1 MCO2 Q10 Q25 Q50 Q75 Q90 using "C:\Users\Usuario\Documents\INVESTIGACIONES\CERES2025\resultados_mincer.html", replace  ///
    b(%7.2f) star(* 0.10 ** 0.05 *** 0.01) ///
    stats(N r2 r2_p, fmt(0 2 2) labels("Observaciones" "R²" "R² ajustado")) ///
    title("Comparación: MCO vs. Regresión Cuantílica") ///
    mtitle("MCO Simple" "MCO Ampliado" "Q10" "Q25" "Q50" "Q75" "Q90")
	
*Nota: En mi caso, uso la exportacion en html debido a que mi dispositivo no reconoce los archivos excel generados por stata, por lo cual lo abro desde la carpeta con excel, Elimino los = y ". tambien se puede copiar y pegar como html

*Nota: por defecto crea una fila adicional de los SE

