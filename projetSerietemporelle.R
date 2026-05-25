###--------------- Projet Série temporelle ------------------#############
#hargement des données :
spx500=read.csv('C:/Users/papis/OneDrive/Desktop/serie temporelle/spx.csv')
#Changer le format des dates en année-mois-jour :
spx500$date <- as.Date(spx500$date, format = "%d-%b-%y")
str(spx500)
#Données manquantes :
null_values <- is.na(spx500)
num_na_values <- sum(null_values)
num_na_values # aucune valeur manquante

#Convertir les données en série chronologique :
pis = ts(spx500$close, frequency = 12, start = c(1986, 1), end = c(2018, 6))
# Ce sont les données mensuelles
plot(pis, ylab = "Close", main = "Cours de clôture quotidiens bruts de
l'indice S&P 500 de 1986 à 2018", col = 'darkblue') # bruts = non-ajustés
# Visualiser la série brute :
dat = pis
plot.ts(dat, ylab = 'X(t)', main = 'Série brute', col = 'darkorange')
acf(dat, main = 'FAC série brute', lag.max = 120, col = 'darkblue')
#Tests de la racine unité et de non-stationnarité sur la série brute :



library("tseries")
adf.test(dat) # test de Dickey-Fuller augmenté
pp.test(dat) # test de Phillips-Perron
kpss.test(dat) # test de Kwiatkowski-Phillips-Schmidt-Shi
par(mfrow=c(2,2))
#Série corrigée de la tendance :
ds <- diff(dat, lag = 1, differences = 1)
plot.ts(ds, ylab = 'X(t) - X(t-1)', main = 'Série corrigée de la tendance',
        col = 'black')
#Tests de la racine unité et de non-stationnarité sur la série corrigée de la tendance :
adf.test(ds)
pp.test(ds)
kpss.test(ds)
#Choix des ordres p et q :
acf(ds, lag.max = 60, main = 'FAC série corrigée de la tendance', col = 'darkgreen')
pacf(ds, lag.max = 60, main = 'FACP série corrigée de la tendance', col = 'darkred')
#ARIMA(p, 1, q) avec p appartien à {0, 4} et q appartien à {0,1} :
library(forecast)
arima1 <- Arima(dat, order = c(0, 1, 0), include.drift = TRUE)
arima5 <- Arima(dat, order = c(1, 1, 0), include.drift = TRUE)
arima3 <- Arima(dat, order = c(2, 1, 0), include.drift = TRUE)
arima4 <- Arima(dat, order = c(3, 1, 0), include.drift = TRUE)
arima5 <- Arima(dat, order = c(4, 1, 0), include.drift = TRUE)
arima2 <- Arima(dat, order = c(0, 1, 1), include.drift = TRUE)
arima7 <- Arima(dat, order = c(1, 1, 1), include.drift = TRUE)
arima8 <- Arima(dat, order = c(2, 1, 1), include.drift = TRUE)
arima9 <- Arima(dat, order = c(3, 1, 1), include.drift = TRUE)



## On choisit le modèle ayant le plus petit AIC

arima1$aic 
arima2$aic 
arima3$aic
arima4$aic
arima5$aic
arima6$aic 
arima7$aic
arima8$aic
arima9$aic



#Validation du modèle ARIMA(1, 1, 1) :
for(i in 1:10){
  box = Box.test(arima5$resid, lag = i, type = "Ljung-Box")
  print(paste("Pour lag =", i, "la p-valeur vaut", box$p.value))
}

for(i in 1:10){
  box = Box.test(arima5$resid, lag = i, type = "Box-Pierce")
  print(paste("Pour lag =", i, "la p-valeur vaut", box$p.value))
}
#ACF des résidus :
  acff6 <- acf(arima5$resid, lag.max = 60, main = ' FAC résidus ARIMA(1, 1, 1)',
               plot = TRUE, col = 'darkgreen')
shapiro.test(arima5$resid) # test de Shapiro-Wilk
#Prévisions de nos données initiales avec ARIMA(1, 1, 1) :
pred <- forecast(arima5, h = 6) # jusqu'à la fin de l'année 2018
pred$mean
per = 12
# additif avec paramètres estimés
hol = HoltWinters(pis)
phol = predict(hol, 6*per, prediction.interval = FALSE)
plot(hol, phol, main = 'Prévisions')
pred <- forecast(arima2, h = 6*per)
yy = ts(pred$mean, start = c(2018, 7), end = c(2024, 6), freq = 12)
lines(yy, lty = 1, col = 'blue')
legend("topleft", c("Série brute", "Prévisions-Holt (additif)",
                    "Prévisions-ARIMA(0, 1, 1)"),
       lty = 1, col = c("black", "red", "blue"))


# multiplicatif avec paramètres estimés
hol = HoltWinters(pis, seasonal = "multiplicative")
phol = predict(hol, 6*per, prediction.interval = FALSE)
plot(hol, phol, main = 'Prévisions')
pred <- forecast(arima5, h = 6*per)
yy = ts(pred$mean, start = c(2018, 7), end = c(2024, 6), freq = 12)
lines(yy, lty = 1, col = 'blue')
legend("topleft", c("Série brute", "Prévisions-Holt (multiplicatif)",
                    "Prévisions-ARIMA(1, 1, 1)"),
       lty = 1, col = c("black", "red", "blue"))

arima_opti = auto.arima(pis, ic = 'aic')
arima_opti



