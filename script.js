// ============================================================
// Theophylline PK Simulator
// Apple-inspired interactive browser version
// Educational use only. Not for clinical dosing.
// ============================================================

let pkChart = null;

const palette = {
  iceBlue: "#6BD4FF",
  pinkCrystal: "#FFB3E6",
  lavender: "#C7B3FF",
  deepBlue: "#007AFF",
  textMuted: "#8A8F98"
};

// ------------------------------------------------------------
// 1. Basic PK functions
// ------------------------------------------------------------

function calculateKe(halfLife) {
  return Math.log(2) / halfLife;
}

function calculateConcentration(time, dose, bioavailability, ka, ke, vd) {
  if (Math.abs(ka - ke) < 1e-6) {
    return NaN;
  }

  const concentration =
    (bioavailability * dose * ka / (vd * (ka - ke))) *
    (Math.exp(-ke * time) - Math.exp(-ka * time));

  return Math.max(concentration, 0);
}

function generateTimeArray(duration, step = 0.1) {
  const timeArray = [];

  for (let t = 0; t <= duration; t += step) {
    timeArray.push(Number(t.toFixed(2)));
  }

  return timeArray;
}

function calculateAUC(timeArray, concentrationArray) {
  let auc = 0;

  for (let i = 1; i < timeArray.length; i++) {
    const deltaTime = timeArray[i] - timeArray[i - 1];
    const averageConcentration =
      (concentrationArray[i] + concentrationArray[i - 1]) / 2;

    auc += deltaTime * averageConcentration;
  }

  return auc;
}

function calculatePKParameters(timeArray, concentrationArray) {
  let cmax = -Infinity;
  let tmax = 0;

  for (let i = 0; i < concentrationArray.length; i++) {
    if (concentrationArray[i] > cmax) {
      cmax = concentrationArray[i];
      tmax = timeArray[i];
    }
  }

  const auc = calculateAUC(timeArray, concentrationArray);

  return {
    cmax: cmax,
    tmax: tmax,
    auc: auc
  };
}

// ------------------------------------------------------------
// 2. Slider-number synchronisation
// ------------------------------------------------------------

function syncPair(numberId, rangeId) {
  const numberInput = document.getElementById(numberId);
  const rangeInput = document.getElementById(rangeId);

  if (!numberInput || !rangeInput) return;

  numberInput.addEventListener("input", function () {
    rangeInput.value = numberInput.value;
    runSimulation();
  });

  rangeInput.addEventListener("input", function () {
    numberInput.value = rangeInput.value;
    runSimulation();
  });
}

function setupInputSync() {
  syncPair("dose", "doseRange");
  syncPair("bioavailability", "bioavailabilityRange");
  syncPair("vd", "vdRange");
  syncPair("halfLife", "halfLifeRange");
  syncPair("kaIR", "kaIRRange");
  syncPair("kaER", "kaERRange");
  syncPair("duration", "durationRange");
}

// ------------------------------------------------------------
// 3. Simulation
// ------------------------------------------------------------

function runSimulation() {
  const dose = Number(document.getElementById("dose").value);
  const bioavailability = Number(document.getElementById("bioavailability").value);
  const vd = Number(document.getElementById("vd").value);
  const halfLife = Number(document.getElementById("halfLife").value);
  const kaIR = Number(document.getElementById("kaIR").value);
  const kaER = Number(document.getElementById("kaER").value);
  const duration = Number(document.getElementById("duration").value);

  if (
    dose <= 0 ||
    bioavailability <= 0 ||
    vd <= 0 ||
    halfLife <= 0 ||
    kaIR <= 0 ||
    kaER <= 0 ||
    duration <= 0
  ) {
    return;
  }

  const ke = calculateKe(halfLife);
  const timeArray = generateTimeArray(duration, 0.1);

  const irConcentration = timeArray.map((time) =>
    calculateConcentration(time, dose, bioavailability, kaIR, ke, vd)
  );

  const erConcentration = timeArray.map((time) =>
    calculateConcentration(time, dose, bioavailability, kaER, ke, vd)
  );

  const irPK = calculatePKParameters(timeArray, irConcentration);
  const erPK = calculatePKParameters(timeArray, erConcentration);

  updateChart(timeArray, irConcentration, erConcentration);
  updateSummaryTable(irPK, erPK);
  updateInterpretation(irPK, erPK);
}

// ------------------------------------------------------------
// 4. Chart rendering
// ------------------------------------------------------------

function updateChart(timeArray, irConcentration, erConcentration) {
  const ctx = document.getElementById("pkChart").getContext("2d");

  if (pkChart !== null) {
    pkChart.destroy();
  }

  const gradientIR = ctx.createLinearGradient(0, 0, 0, 420);
  gradientIR.addColorStop(0, "rgba(107, 212, 255, 0.28)");
  gradientIR.addColorStop(1, "rgba(107, 212, 255, 0.02)");

  const gradientER = ctx.createLinearGradient(0, 0, 0, 420);
  gradientER.addColorStop(0, "rgba(255, 179, 230, 0.28)");
  gradientER.addColorStop(1, "rgba(255, 179, 230, 0.02)");

  pkChart = new Chart(ctx, {
    type: "line",
    data: {
      labels: timeArray,
      datasets: [
        {
          label: "Immediate-release",
          data: irConcentration,
          borderColor: palette.iceBlue,
          backgroundColor: gradientIR,
          borderWidth: 3,
          pointRadius: 0,
          tension: 0.28,
          fill: true
        },
        {
          label: "Extended-release",
          data: erConcentration,
          borderColor: palette.pinkCrystal,
          backgroundColor: gradientER,
          borderWidth: 3,
          pointRadius: 0,
          tension: 0.28,
          fill: true
        },
        {
          label: "5 mcg/mL reference",
          data: timeArray.map(() => 5),
          borderColor: "rgba(199, 179, 255, 0.85)",
          borderWidth: 1.5,
          pointRadius: 0,
          borderDash: [6, 6],
          fill: false
        },
        {
          label: "10 mcg/mL reference",
          data: timeArray.map(() => 10),
          borderColor: "rgba(0, 122, 255, 0.58)",
          borderWidth: 1.5,
          pointRadius: 0,
          borderDash: [6, 6],
          fill: false
        },
        {
          label: "20 mcg/mL toxicity-risk reference",
          data: timeArray.map(() => 20),
          borderColor: "rgba(255, 59, 48, 0.48)",
          borderWidth: 1.5,
          pointRadius: 0,
          borderDash: [6, 6],
          fill: false
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      interaction: {
        mode: "index",
        intersect: false
      },
      animation: {
        duration: 520,
        easing: "easeOutQuart"
      },
      plugins: {
        tooltip: {
          backgroundColor: "rgba(255, 255, 255, 0.88)",
          titleColor: "#1D1D1F",
          bodyColor: "#4B5563",
          borderColor: "rgba(255, 255, 255, 0.72)",
          borderWidth: 1,
          padding: 12,
          cornerRadius: 14,
          displayColors: true,
          callbacks: {
            label: function (context) {
              return `${context.dataset.label}: ${Number(context.raw).toFixed(2)} mcg/mL`;
            }
          }
        },
        legend: {
          position: "bottom",
          labels: {
            usePointStyle: true,
            boxWidth: 8,
            boxHeight: 8,
            padding: 18,
            color: "#666A73",
            font: {
              family: "-apple-system, BlinkMacSystemFont, SF Pro Text, Arial",
              size: 12
            }
          }
        }
      },
      scales: {
        x: {
          title: {
            display: true,
            text: "Time after dose (hours)",
            color: "#666A73",
            font: {
              size: 12,
              weight: "600"
            }
          },
          ticks: {
            maxTicksLimit: 10,
            color: "#8A8F98"
          },
          grid: {
            color: "rgba(29, 29, 31, 0.05)"
          }
        },
        y: {
          title: {
            display: true,
            text: "Plasma concentration (mcg/mL)",
            color: "#666A73",
            font: {
              size: 12,
              weight: "600"
            }
          },
          beginAtZero: true,
          ticks: {
            color: "#8A8F98"
          },
          grid: {
            color: "rgba(29, 29, 31, 0.06)"
          }
        }
      }
    }
  });
}

// ------------------------------------------------------------
// 5. Table rendering
// ------------------------------------------------------------

function updateSummaryTable(irPK, erPK) {
  const summaryTable = document.getElementById("summaryTable");

  summaryTable.innerHTML = `
    <tr>
      <td>Immediate-release</td>
      <td>${irPK.cmax.toFixed(2)} mcg/mL</td>
      <td>${irPK.tmax.toFixed(1)} h</td>
      <td>${irPK.auc.toFixed(2)} mcg·h/mL</td>
    </tr>
    <tr>
      <td>Extended-release</td>
      <td>${erPK.cmax.toFixed(2)} mcg/mL</td>
      <td>${erPK.tmax.toFixed(1)} h</td>
      <td>${erPK.auc.toFixed(2)} mcg·h/mL</td>
    </tr>
  `;
}

// ------------------------------------------------------------
// 6. Interpretation
// ------------------------------------------------------------

function updateInterpretation(irPK, erPK) {
  const interpretation = document.getElementById("interpretation");

  let message = "";

  message += `The immediate-release profile reaches a Cmax of ${irPK.cmax.toFixed(
    2
  )} mcg/mL at ${irPK.tmax.toFixed(1)} hours. `;

  message += `The extended-release profile reaches a Cmax of ${erPK.cmax.toFixed(
    2
  )} mcg/mL at ${erPK.tmax.toFixed(1)} hours. `;

  if (erPK.tmax > irPK.tmax) {
    message +=
      "The extended-release profile shows a delayed Tmax, consistent with slower apparent drug input. ";
  }

  if (erPK.cmax < irPK.cmax) {
    message +=
      "The extended-release profile also shows a lower peak concentration, which may reduce peak-related exposure but does not eliminate toxicity risk. ";
  }

  if (irPK.cmax > 20 || erPK.cmax > 20) {
    message +=
      "At least one simulated profile exceeds the 20 mcg/mL reference threshold, suggesting a higher toxicity-risk scenario in this educational model. ";
  } else if (irPK.cmax < 5 && erPK.cmax < 5) {
    message +=
      "Both simulated profiles remain below the 5 mcg/mL reference threshold, suggesting potentially insufficient exposure in this educational model. ";
  } else {
    message +=
      "The simulated values should be interpreted only as educational approximations, not as clinical dosing predictions. ";
  }

  message +=
    "Real theophylline dosing requires therapeutic drug monitoring and patient-specific clinical judgement.";

  interpretation.textContent = message;
}

// ------------------------------------------------------------
// 7. Event listener
// ------------------------------------------------------------

document.addEventListener("DOMContentLoaded", function () {
  setupInputSync();

  document
    .getElementById("simulateButton")
    .addEventListener("click", runSimulation);

  runSimulation();
});